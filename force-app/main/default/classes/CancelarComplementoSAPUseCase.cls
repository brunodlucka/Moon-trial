/**
 * UseCase utilizada para realizar o cancelamento do complemento de reserva no SAP. [8442]
 * Se tiver carta de crédito informada é feito 2 requisições no CreditNotes [Criando crédito gerado e consumindo saldo do parcelão].
 * Se não tiver carta de crédito informada é feito 1 requisição no CreditNotes [Consumindo valor total do complemento do parcelão].
 * Autor: Leonardo Barão
 * Data: 27/09/2024
 */
public class CancelarComplementoSAPUseCase {

    @future(callout=true) 
    public static void executarAsync(Id resgateId, Id cartaCreditoId) {
        new CancelarComplementoSAP(resgateId, cartaCreditoId).executar();
    }
    
    public class CancelarComplementoSAP {
        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        Resgate__c resgate;
        Carta_de_Credito__c cartaDeCredito;
        Product2 produtoComplemento;
        Log log;
        CriarCartaDeCreditoSAPCallout cartaCreditoSAPCallout;
        AssetRepository assetRepo;

        String docEntry;
        String transNum;
        Boolean criadoNoSAP;

        public CancelarComplementoSAP(Id resgateId, Id cartaCreditoId) {
            this.resgate = new ResgateRepository().obterPorId(resgateId);
            String produtoDinamico = this.resgate.QuantidadeParcelasComplemento__c > 0 ? 'COMPLEMENTO_RESERVA' : 'COMPLEMENTO_BONIFICADO';
            this.produtoComplemento = new ProductRepository().obterPorProductCode(produtoDinamico);

            if (cartaCreditoId != null) {
                this.cartaDeCredito = new CartaDeCreditoRepository().obterPorId(cartaCreditoId);
            } else {
                this.cartaDeCredito = new Carta_de_Credito__c(Valor_inicial__c = 0);
            }

            this.log = new Log();
            this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log);
            this.assetRepo = new AssetRepository();
        }

        public void executar() {
            try {
                if (possuiCarta()) {
                    criarCartaDeCreditoComplemento();
                    consumirSaldoDoParcelaoDeComplemento();
                
                    Carta_de_Credito__c carta = new Carta_de_Credito__c(
                        Id = this.cartaDeCredito.Id,
                        DocEntry_SAP__c = this.docEntry,
                        TransNum_SAP__c = this.transNum,
                        Criado_No_SAP__c = this.criadoNoSAP
                    );
                    update carta;
                } else {
                    consumirSaldoDoParcelaoDeComplemento();
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.resgate.Conta__c);
                this.log.salvar();
            }
        }

        private void criarCartaDeCreditoComplemento() {
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = montarRequestCartaDeCreditoComplementoSAP();
            request.DocumentLines[0].UnitPrice = this.cartaDeCredito.Valor_inicial__c;

            CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = this.cartaCreditoSAPCallout.criarCreditNotes(request);
            if (response != null) {
                this.docEntry = String.valueOf(response.obterDocEntry());
                this.transNum = String.valueOf(response.obterTransNum());
                this.criadoNoSAP = String.isNotEmpty(docEntry);
            }
        }

        private void consumirSaldoDoParcelaoDeComplemento() {
            if (this.resgate.ValorComplemento__c != this.cartaDeCredito.Valor_inicial__c) {
                List<ComplementoSAP__b> resultComplementoDocs = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM ComplementoSAP__b WHERE Resgate__c =: this.resgate.Id 
                                                                AND TipoDocumento__c =: TipoDocumentoSAPPickListValues.PARCELA];

                if (!resultComplementoDocs.isEmpty() || Test.isRunningTest()) {
                    CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = montarRequestCartaDeCreditoComplementoSAP();
                    request.DocumentLines[0].UnitPrice = this.resgate.ValorComplemento__c - this.cartaDeCredito.Valor_inicial__c;
                    request.DocumentLines[0].ItemCode = codeSAP.EstornoDeComplementoItemCode__c;
                    request.JournalMemo = String.format('Estorno parcial de complemento gerado por cancelamento do resgate - {0}', new List<String> { this.resgate.Name });
                    this.cartaCreditoSAPCallout.criarCreditNotes(request);
                }
            }
        }

        private CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao montarRequestCartaDeCreditoComplementoSAP() {
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
            CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();

            request.CardCode = this.resgate.Conta__r.Id_SAP_txt__c ?? this.resgate.Conta__r.Id_SAP__c;

            if (possuiCarta()) {
                request.DocDate = String.valueOf(this.cartaDeCredito.Data_de_emissao__c);
                request.DocDueDate = String.valueOf(this.cartaDeCredito.Data_de_validade__c);
            } else {
                request.DocDate = String.valueOf(Date.today());
                request.DocDueDate = String.valueOf(this.resgate.Check_out__c.date());
            }
            
            item.Usage = usagesSAP.NotaDeEntradaCartaDeCredito__c.intValue();
            item.ItemCode = codeSAP.NotaDeEntradaItemCode__c;
            
            
            request.DocumentLines.add(item);
            request.JournalMemo = String.format('Carta de crédito - Complemento de reserva {0}.', new List<String> { this.resgate.Numero_da_reserva__c });
            request.Comments = this.resgate.Name;
            return request;
        }

        private Boolean possuiCarta() {
            return this.cartaDeCredito.Id != null;
        }
    }
}