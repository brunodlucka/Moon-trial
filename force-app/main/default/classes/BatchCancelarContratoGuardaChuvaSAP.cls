// Batch responsável por persistir o cancelamento do Contrato Guarda Chuva no SAP, em casos onde a flag ImpossibilidadeDeCancelamentoSAP__c esteja marcada.
// O contrato só pode ser cancelado no SAP caso NÃO hajam pedidos em aberto.
public without sharing class BatchCancelarContratoGuardaChuvaSAP implements Database.Batchable<sObject>, Schedulable, Database.AllowsCallouts{

    ContractRepository contractRepo = new ContractRepository();
    Log log = new Log();
    PedidoSAPCallout pedidoSAPCallout = new pedidoSAPCallout(log);
    AssinaturaSAPCallout assinaturaSAPCallout = new AssinaturaSAPCallout(log);
    SubscriptionRepository subRepo = new SubscriptionRepository();
    
    public void execute(SchedulableContext sc) {
        Database.executeBatch(this, 5);       
    }

    public List<Contract> start(Database.BatchableContext bc) {

        ParametrosSAP__mdt prazosSAP = ParametrosSAP__mdt.getInstance('PrazoPadrao');
        Integer prazoPadrao = Integer.valueOf(prazosSAP.PrazoPadraoCancelamento__c);
        Date prazoEmData = Date.today().addDays(- prazoPadrao);

        return contractRepo.obterContratosComImpossibilidadeDeCancelamentoNoSAP(prazoEmData);
    }

    public void execute(Database.BatchableContext bc, List<Contract> contratos){

        Map<Id, Contract> idContratoMap = new Map<Id, Contract>();

        for (Contract contrato : contratos) {
            if(!verificaSeClientePossuiPedidoAbertoNoSAP(contrato)){
                idContratoMap.put(contrato.Id, contrato);
            }
        }

        System.debug('<<< idContratoMap >>>> ' + idContratoMap);

        if(!idContratoMap.isEmpty()){
            List<SBQQ__Subscription__c> assinaturas = subRepo.obterAssinaturasParaCancelamentoSAP(idContratoMap.keySet());
            Set<Id> contratosCancelados = new Set<Id>();
            List<Contract> contratosParaAtualizar = new List<Contract>();

            System.debug('<<< assinaturas >>>> ' + assinaturas);

            for (SBQQ__Subscription__c assinatura : assinaturas) {
                
                if(!contratosCancelados.contains(assinatura.SBQQ__Contract__c)){

                    Boolean assinaturaCancelada = cancelarAssinaturaSAP(assinatura, idContratoMap.get(assinatura.SBQQ__Contract__c));
                    contratosCancelados.add(assinatura.SBQQ__Contract__c);

                    if (assinaturaCancelada) {
                        Contract contratoParaAtualizar = new Contract(Id = assinatura.SBQQ__Contract__c);
                        contratoParaAtualizar.ImpossibilidadeDeCancelamentoSAP__c = false;
                        contratosParaAtualizar.add(contratoParaAtualizar);
                    }
                }                
            }

            if(contratosParaAtualizar.size() > 0) contractRepo.atualizar(contratosParaAtualizar);
        }

        log.salvar();
    }

    public void finish(Database.BatchableContext bc) {}

    private Boolean verificaSeClientePossuiPedidoAbertoNoSAP(Contract contrato) {
        try {
            System.debug('<<< verificaSeClientePossuiPedidoAbertoNoSAP >>>> ');
            String idSAP = contrato.Account.Id_SAP_txt__c ?? contrato.Account.Id_SAP__c;
            PedidoSAPCallout.PedidoResponse pedidoResponse = this.pedidoSAPCallout.consultar(montarFiltro(idSAP));

            System.debug('<<< pedidoResponse >>>> ' + pedidoResponse);
            System.debug('<<< pedidoResponse.clienteTemPedidoAberto() >>>> ' + pedidoResponse.clienteTemPedidoAberto());

            return pedidoResponse.clienteTemPedidoAberto();
        } catch (Exception ex) {
            System.debug('Exception Cancelamento - BatchCancelarContratoGuardaChuvaSAP - verificaSeClientePossuiPedidoAbertoNoSAP - ' + ex.getStackTraceString());
            return true;
        }
    }

    private String montarFiltro(String idClienteSap){
        return '?$filter=DocumentStatus+ne+\'bost_Close\'+and+CardCode+eq+\'' + idClienteSap + '\'';
    }

    private Boolean cancelarAssinaturaSAP(SBQQ__Subscription__c assinatura, contract contratoFilho) {
        try {

            System.debug('contratoFilho.Id_Assinatura_SAP__c) --> ' + contratoFilho.Id_Assinatura_SAP__c);
            AssinaturaSAPCallout.SubscriptionResponse subscriptionResponse = this.assinaturaSAPCallout.consultar(contratoFilho.Id_Assinatura_SAP__c);
            AssinaturaSAPCallout.Subscription subscriptionStatus = new AssinaturaSAPCallout.Subscription();
            subscriptionStatus.Status = 'asOnHold';
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);
            
            AssinaturaSAPCallout.Subscription subscriptionDados = new AssinaturaSAPCallout.Subscription();
            List<AssinaturaSAPCallout.BlanketAgreementsItemsLine> listaItemsLine = new List<AssinaturaSAPCallout.BlanketAgreementsItemsLine>();
            for(AssinaturaSAPCallout.BlanketAgreementsItemsLine item : subscriptionResponse.getItensAssinatura()){
                if(item.ItemNo == assinatura.SBQQ__Product__r.IdSAP__c){
                    listaItemsLine.add(new AssinaturaSAPCallout.BlanketAgreementsItemsLine().criar(1, 0.0, 0.0, item));
                    break;
                }
            }
            subscriptionDados.BlanketAgreements_ItemsLines = listaItemsLine;
            this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionDados);
            
            subscriptionStatus.Status = 'asTerminated';
            subscriptionStatus.U_CancMemo = 'Cancelamento a pedido';
            subscriptionStatus.TerminateDate = String.valueOf(Date.today());
            Integer statusCode = this.assinaturaSAPCallout.atualizar(contratoFilho.Id_Assinatura_SAP__c, subscriptionStatus);

            return assinaturaCanceladaComSucesso(statusCode);

        } catch (Exception ex) {
            System.debug('Exception Cancelamento - BatchCancelarContratoGuardaChuvaSAP - cancelarAssinaturaSAP - ' + ex.getStackTraceString());
            System.debug('Exception Cancelamento - BatchCancelarContratoGuardaChuvaSAP - cancelarAssinaturaSAP - ' + ex.getMessage());
        }

        return false;
    }

    private Boolean assinaturaCanceladaComSucesso(Integer statusCode) {return statusCode == 200 || statusCode == 201 || statusCode == 204;}
}