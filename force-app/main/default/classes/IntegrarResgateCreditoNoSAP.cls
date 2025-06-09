//IntegrarResgateCreditoNoSAPTest
public class IntegrarResgateCreditoNoSAP {
    Log log;
    TokenSAP token;

    List<Resgate_de_Credito__c> resgatesDeCredito;

    ParcelinhaSAPCallout parcelinhaSAPCallout;
    ReconciliacaoSAPCallOut reconciliacaoSAPCallout;

    public IntegrarResgateCreditoNoSAP(List<Resgate_de_Credito__c> resgatesDeCredito) {
        this.resgatesDeCredito = resgatesDeCredito;

        this.log = new Log();
        this.token = new TokenSAP(this.log);
        this.parcelinhaSAPCallout = new ParcelinhaSAPCallout(this.log, this.token);
        this.reconciliacaoSAPCallout = new ReconciliacaoSAPCallOut(this.log, this.token);
    }

    public void executar() {
        List<Log__c> logsGerados = new List<Log__c>();

        for (Resgate_de_Credito__c resgateCredito : resgatesDeCredito) {
            this.log.logs.clear();

            try {
                Map<Integer,ParcelaSAPCallout.Parcelinha> parcelinhasParaReconciliar = preencheMapaDeParcelinhasParaAtualizar(resgateCredito);
                criarReconciliacaoInterna(resgateCredito, parcelinhasParaReconciliar);
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            }

            this.log.setContaId(resgateCredito.Conta__c);
            logsGerados.addAll(this.log.logs);
        }

        insert logsGerados;
        update resgatesDeCredito;
    }

    private Map<Integer,ParcelaSAPCallout.Parcelinha> preencheMapaDeParcelinhasParaAtualizar(Resgate_de_Credito__c resgateCredito) {
        String docEntryParcela = resgateCredito.ItemDeManutencao__r?.DocEntry__c ?? resgateCredito.QuoteLine__r?.DocEntry__c;
        Item_de_manutencao__c itemAbatimento = resgateCredito.ItemDeManutencaoAbatimento__r;

        if (String.isEmpty(docEntryParcela)) { throw new GenericException('O DocEntry do parcelao referencia nao existe'); }
        if (String.isEmpty(resgateCredito.Carta_de_credito__r?.DocEntry_SAP__c)) { throw new GenericException('O DocEntry da carta de credito referencia nao existe'); }

        Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar = new Map<Integer,ParcelaSAPCallout.Parcelinha>();
        ParcelinhaSAPCallout.ParcelinhaResponse parcelinhaResponse = this.parcelinhaSAPCallout.obterParcelinhas(docEntryParcela);

        if (parcelinhaResponse != null && !parcelinhaResponse.value.isEmpty()) {
            for (ParcelinhaSAPCallout.Parcelinha parcelinha : parcelinhaResponse.value) {
                String dataPadrao = parcelinha.DueDate.substring(0, 4) + '-' + parcelinha.DueDate.substring(4, 6) + '-' + parcelinha.DueDate.substring(6);
                Date dataVencParcelinha = Date.valueOf(dataPadrao);
                Decimal saldoParcelinha = parcelinha.InsTotal - parcelinha.PaidToDate;

                Date dataCriacao = itemAbatimento.DataCriacaoVindi__c ?? resgateCredito.CreatedDate.date();

                // parcela unica
                if (parcelinhaResponse.value.size() == 1 && parcelinhaResponse.value[0].DocTotal == parcelinhaResponse.value[0].InsTotal) {
                    if (saldoParcelinha > 0 && dataVencParcelinha > dataCriacao) {
                        ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                        installment.InstallmentId = '1';
                        installment.Total = saldoParcelinha;

                        mapParcelinhasParaAtualizar.put(1, installment);
                    }
                } else {
                    if (mapParcelinhasParaAtualizar.size() == itemAbatimento.CiclosTotais__c) { break; }

                    if (saldoParcelinha > 0 && dataVencParcelinha > dataCriacao) {
                        ParcelaSAPCallout.Parcelinha installment = new ParcelaSAPCallout.Parcelinha();
                        installment.InstallmentId = parcelinha.InstlmntID.toString();
                        installment.Total = saldoParcelinha;

                        mapParcelinhasParaAtualizar.put(parcelinha.InstlmntID, installment);
                    }
                }
            }

            if (mapParcelinhasParaAtualizar.size() < itemAbatimento.CiclosTotais__c) { 
                throw new GenericException('Não foi possível reconciliar todos os ciclos do abatimento'); 
            }
        }

        return mapParcelinhasParaAtualizar;
    }

    private void criarReconciliacaoInterna(Resgate_de_Credito__c resgateCredito, Map<Integer,ParcelaSAPCallout.Parcelinha> mapParcelinhasParaAtualizar) {
        String docEntryParcela = resgateCredito.ItemDeManutencao__r?.DocEntry__c ?? resgateCredito.QuoteLine__r?.DocEntry__c;
        String transNumParcela = resgateCredito.ItemDeManutencao__r?.TransNum__c ?? resgateCredito.QuoteLine__r?.TransNum__c;

        ComandoReconciliacao comando = new ComandoReconciliacao();
        comando.shortName = resgateCredito.Conta__r.Id_SAP_txt__c ?? resgateCredito.Conta__r.Id_SAP__c;
        comando.reconcileAmount = resgateCredito.Valor_resgatado__c;

        comando.srcObjAbsCartaDeCredito = Integer.valueOf(resgateCredito.Carta_de_credito__r.DocEntry_SAP__c);
        comando.transIdCartaDeCredito = Integer.valueOf(resgateCredito.Carta_de_credito__r.TransNum_SAP__c);
        
        comando.srcObjAbsParcelaUnica = Integer.valueOf(docEntryParcela);
        comando.transIdParcelaUnica = Integer.valueOf(transNumParcela);

        System.debug('Comando::: ' + comando);
        System.debug('mapParcelinhasParaAtualizar::: ' + mapParcelinhasParaAtualizar);
        System.debug('mapParcelinhasParaAtualizar Size::: ' + mapParcelinhasParaAtualizar.size());

        ReconciliacaoSAPCallOut.ReconciliationResponse response = this.reconciliacaoSAPCallOut.criarReconciliacaoPorParcelinha(comando, mapParcelinhasParaAtualizar);
        resgateCredito.ReconNum__c = response?.ReconNum;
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