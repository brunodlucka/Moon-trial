/**
 * UseCase utilizada para criar as cartas de credito no SAP referente ao complemento de reserva. [8086]
 * Autor: Leonardo Barão
 * Data: 14/09/2024
 */
public class CartaCreditoComplementoSAPUseCase {

    @future(callout=true) 
    public static void executarAsync(Id resgateId, Id cartaCreditoId) {
        new CartaCreditoComplementoSAP(resgateId, cartaCreditoId).executar();
    }
    
    public class CartaCreditoComplementoSAP {
        Resgate__c resgate;
        Carta_de_Credito__c cartaDeCredito;
        Product2 produtoComplemento;
        Log log;
        CriarCartaDeCreditoSAPCallout cartaCreditoSAPCallout;

        String docEntry;
        String transNum;
        Boolean criadoNoSAP;

        public CartaCreditoComplementoSAP(Id resgateId, Id cartaCreditoId) {
           this.produtoComplemento = new ProductRepository().obterPorProductCode('COMPLEMENTO_RESERVA');
           this.resgate = new ResgateRepository().obterPorId(resgateId);
           this.cartaDeCredito = new CartaDeCreditoRepository().obterPorId(cartaCreditoId);

           this.log = new Log();
           this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log);
        }

        public void executar() {
            try {
                criarCartaDeCreditoComplemento();
                criarCartaDeCreditoComplementoAtreladoAoInvoice();
                
                Carta_de_Credito__c carta = new Carta_de_Credito__c(
                    Id = this.cartaDeCredito.Id,
                    DocEntry_SAP__c = this.docEntry,
                    TransNum_SAP__c = this.transNum,
                    Criado_No_SAP__c = this.criadoNoSAP
                );
                update carta;
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.cartaDeCredito.Conta__c);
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

        private void criarCartaDeCreditoComplementoAtreladoAoInvoice() {
            if (this.resgate.ValorComplemento__c != this.cartaDeCredito.Valor_inicial__c) {
                List<ComplementoSAP__b> resultComplementoDocs = [SELECT Id, DocEntry__c, DocNum__c, TransNum__c FROM ComplementoSAP__b WHERE Resgate__c =: this.resgate.Id 
                                                                AND TipoDocumento__c =: TipoDocumentoSAPPickListValues.PARCELA];

                if (!resultComplementoDocs.isEmpty()) {
                    CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = montarRequestCartaDeCreditoComplementoSAP();
                    request.DocumentLines[0].UnitPrice = this.resgate.ValorComplemento__c - this.cartaDeCredito.Valor_inicial__c;
                    request.DocumentLines[0].BaseType = '13';
                    request.DocumentLines[0].BaseEntry = resultComplementoDocs[0].DocEntry__c;
                    request.DocumentLines[0].BaseLine = '0';
                    this.cartaCreditoSAPCallout.criarCreditNotes(request);
                }
            }
        }

        private CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao montarRequestCartaDeCreditoComplementoSAP() {
            CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
            request.CardCode = this.cartaDeCredito.Conta__r.Id_SAP__c;
            request.ControlAccount = String.valueOf(this.produtoComplemento.Control_Account__c);
            request.DocDate = String.valueOf(this.cartaDeCredito.Data_de_emissao__c);
            request.DocDueDate = String.valueOf(this.cartaDeCredito.Data_de_validade__c);

            CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
            item.FreeText = String.format('Carta de crédito do cliente - Complemento de reserva {0}.', new List<String> { this.cartaDeCredito.Conta__r.Id_SAP__c });
            item.Usage = 52;
            item.ItemCode = this.produtoComplemento.IdSAP__c;
            
            request.DocumentLines.add(item);
            return request;
        }
    }
}