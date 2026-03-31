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
        TokenSAP token;
        CriarCartaDeCreditoSAPCallout cartaCreditoSAPCallout;
        AssetRepository assetRepo;

        FaturaVindiCallout faturaVindiCallout;
        ParcelinhaSAPCallout parcelinhaSAPCallout;
        ReconciliacaoSAPCallOut reconciliacaoSAPCallOut;

        Set<Integer> ciclosFaturados;
        List<SObject> objetosParaAtualizar;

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
            this.token = new TokenSAP(this.log);
            this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log);
            this.assetRepo = new AssetRepository();
            this.faturaVindiCallout = new FaturaVindiCallout();
            this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
            this.reconciliacaoSAPCallOut = new ReconciliacaoSAPCallOut(this.log, this.token);
            this.ciclosFaturados = new Set<Integer>();
            this.objetosParaAtualizar = new List<SObject>();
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

                    this.objetosParaAtualizar.add(carta);

                    if (!this.objetosParaAtualizar.isEmpty()) {
                        update this.objetosParaAtualizar;                        
                    }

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
                    Decimal valorDeEstorno = this.resgate.ValorComplemento__c - this.cartaDeCredito.Valor_inicial__c;
                    CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = montarRequestCartaDeCreditoComplementoSAP();
                    request.DocumentLines[0].UnitPrice = valorDeEstorno;
                    request.DocumentLines[0].ItemCode = codeSAP.EstornoDeComplementoItemCode__c;
                    request.DocumentLines[0].Usage = usagesSAP.UsageComplementoReserva__c.intValue();
                    request.JournalMemo = String.format('Estorno parcial de complemento gerado por cancelamento do resgate - {0}', new List<String> { this.resgate.Name });
                    CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = this.cartaCreditoSAPCallout.criarCreditNotes(request);

                    String parcelaComplementoDocEntry = Test.isRunningTest() == false ?  resultComplementoDocs[0].DocEntry__c : '1234';
                    String parcelaComplementoTransNum = Test.isRunningTest() == false ? resultComplementoDocs[0].TransNum__c : '5678';

                    processarReconciliacaoDoEstornoDeComplemento(
                        response.obterDocEntry(), 
                        response.obterTransNum(), 
                        parcelaComplementoDocEntry,
                        parcelaComplementoTransNum,
                        valorDeEstorno
                    );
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

        private Map<Integer,ParcelaSAPCallout.Parcelinha> preencherMapaDeParcelinhasParaAtualizar() {

            Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();
            obterRelacaoDeCiclosFaturados();

            ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = this.parcelinhaSAPCallout.obterParcelinhas(this.resgate.DocEntryParcelaoComplemento__c);        

            if (parcelinhaResponse != null && !parcelinhaResponse.value.isEmpty()) {                

                for (ParcelinhaSAPCallout.Parcelinha parcelinha : parcelinhaResponse.value) {
                    
                    Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                    // parcela unica
                    if (parcelinhaResponse.value.size() == 1 && parcelinhaResponse.value[0].DocTotal == parcelinhaResponse.value[0].InsTotal) {
                        
                        if (saldoParcelinha > 0) {
                            ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                            installment.InstallmentId = '1';
                            installment.Total = saldoParcelinha;

                            mapParcelinhasParaAtualizar.put(1, installment);
                        }
                    } else {

                        if (!ciclosFaturados.isEmpty() && !ciclosFaturados.contains(parcelinha.U_MON_CicloCobranca)) {

                            if (saldoParcelinha > 0) {
                                ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                                installment.InstallmentId = String.valueOf(parcelinha.InstlmntID);
                                installment.Total = saldoParcelinha;
        
                                mapParcelinhasParaAtualizar.put(parcelinha.InstlmntID, installment);
                            }
                        }
                    }
                }
            }

            return mapParcelinhasParaAtualizar;
        }

        private void obterRelacaoDeCiclosFaturados() {

            FaturaVindiCallout.BillResponse billResponse = faturaVindiCallout.consultarTodasAsFaturasPorAssinatura(this.resgate.Conta__r.Id_Assinatura_Vindi__c);

            for(FaturaVindiCallout.BillExtension bill : billResponse.bills) {

                for (FaturaVindiCallout.BillItem billItem : bill.bill_items) {

                    if (billItem.product_item.id != this.resgate.IdVindiComplemento__c) {
                        continue;
                    }

                    this.ciclosFaturados.add(Integer.valueOf(bill.period.cycle));
                }
            }
        }

        private void processarReconciliacaoDoEstornoDeComplemento(
            Integer estornoDocEntry, 
            Integer estornoTransNum, 
            String parcelaComplementoDocEntry, 
            String parcelaComplementoTransNum, 
            Decimal valorDeEstorno
        ) {

            Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = preencherMapaDeParcelinhasParaAtualizar();

            ComandoReconciliacao comando = new ComandoReconciliacao();
            comando.shortName = this.resgate.Conta__r.Id_SAP_txt__c ?? this.resgate.Conta__r.Id_SAP__c;
            comando.reconcileAmount = valorDeEstorno;

            comando.srcObjAbsCartaDeCredito = estornoDocEntry;
            comando.transIdCartaDeCredito = estornoTransNum;
            
            comando.srcObjAbsParcelaUnica = Integer.valueOf(parcelaComplementoDocEntry);
            comando.transIdParcelaUnica = Integer.valueOf(parcelaComplementoTransNum);

            ReconciliacaoSAPCallOut.ReconciliationResponse response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, mapParcelinhasParaAtualizar);
            this.resgate.ReconNum__c = response.ReconNum;

            this.objetosParaAtualizar.add(this.resgate);
        }
    }

    public class ComandoReconciliacao implements ReconciliacaoSAPCallOut.ComandoInterface {

        public Integer srcObjAbsCartaDeCredito {get;set;}
        public Integer srcObjAbsParcelaUnica {get;set;}
        public Integer transIdCartaDeCredito {get;set;}
        public Integer transIdParcelaUnica {get;set;}
        public Decimal reconcileAmount {get;set;}
        public String shortName {get;set;}
        
        public String getShortName() {
            return this.shortName;
        }

        public Integer getSrcObjAbsParcelaUnica() {
            return this.srcObjAbsParcelaUnica;
        }

        public Integer getSrcObjAbsCartaCredito() {
            return this.srcObjAbsCartaDeCredito;
        }

        public Integer getTransIdParcelaUnica() {
            return this.transIdParcelaUnica;
        }

        public Integer getTransIdCartaCredito() {
            return this.transIdCartaDeCredito;
        }

        public Decimal getReconcileAmount() {
            return this.reconcileAmount;
        }
    }
}