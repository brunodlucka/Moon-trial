public class LimiteDeCreditoPosValorUseCase {
    public Map<Id, Opportunity> oldRecordMap;
    public List<Opportunity> newRecordList;

    public LimiteDeCreditoPosValorUseCase(Map<Id,Opportunity> oldRecordMap, List<Opportunity> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {

        List<Opportunity> oportunidadesParaAtualizar = new List<Opportunity>();

        for (Opportunity oportunidade : newRecordList) {
            if(devePassarPeloFluxo(oportunidade)){
                if(calcularNovaCarencia(oportunidade)){
                    oportunidadesParaAtualizar.add(oportunidade);
                }
            }
        }

        if(oportunidadesParaAtualizar.size() > 0) update oportunidadesParaAtualizar;

    }

    private Boolean calcularNovaCarencia(Opportunity oportunidade){

        Boolean deveConsultarCartaoNaVindi = false;
        Boolean deveAtualizarOportunidade  = false;

        if(oportunidade.Amount > oportunidade.Limite_de_Credito__c){

            oportunidade.Descricao_de_Pendencia__c = 'Valor da oportunidade é menor que o Limite de Crédito. Realizar análise manual!';
            oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.COM_PENDENCIAS;
            deveAtualizarOportunidade = true;
            return deveAtualizarOportunidade;

        }else {

            switch on oportunidade.Forma_de_Pagamento__c.toUpperCase() {

                when 'BB REALIZA' {

                    oportunidade.Descricao_de_Pendencia__c = 'Método de Pagamento BB Realiza. Realizar análise manual!';
                    deveAtualizarOportunidade = true;
                    return deveAtualizarOportunidade;

                }
                when 'PIX' {

                    oportunidade.Carencia__c = '1 parcela';
                    deveAtualizarOportunidade = true;
                    return deveAtualizarOportunidade;

                }
                when 'CARTÃO DE CRÉDITO' {

                    deveConsultarCartaoNaVindi = true;
                    if(oportunidade.Recorrencia__c == OpportunityPickListsValues.ANUAL_CARTAO_CREDITO){
                        oportunidade.Carencia__c = '1 parcela';
                        deveAtualizarOportunidade = true;
                    }
                }
            }

            if(deveConsultarCartaoNaVindi){
                validarAdimplenciaNoCartao(oportunidade.Id);
            }else {
                System.enqueueJob(new EnvioBiometriaFacialUseCase(oportunidade));
            }
            return deveAtualizarOportunidade;
        }
    }

    @future (callout = true)
    private static void validarAdimplenciaNoCartao(String oportunidadeId){
        OpportunityRepository opportunityRepo = new OpportunityRepository();
        Opportunity oportunidade = opportunityRepo.obterPorId(oportunidadeId);
        String vindiId = oportunidade.Account.Id_Vindi__c;
        Boolean atualizarOportunidadeErroValidacao = false;

        PerfilPagamentoVindiCallOut perfilPagamentoVindiCallOut = new PerfilPagamentoVindiCallOut();
        PerfilPagamentoVindiCallOut.PaymentProfileResponse resposta = perfilPagamentoVindiCallOut.obterPerfilDePagamento(oportunidade.IdVindiPerfilPagamento__c);

        if(resposta != null && resposta.payment_profile.card_number_last_four != null && resposta.payment_profile.card_number_first_six != null){

            String primeirosSeis = resposta.payment_profile.card_number_first_six;
            String ultimosQuatro = resposta.payment_profile.card_number_last_four;
            Boolean adimplente = true;

            PerfilPagamentoVindiCallOut.PaymentProfileList listaPerfisDePagamento = perfilPagamentoVindiCallOut.obterPerfisDePagamentoPorCartao(primeirosSeis, ultimosQuatro);

            if(!listaPerfisDePagamento.falhaNaChamada()){

                for (PerfilPagamentoVindiCallOut.PaymentProfilesResponse perfil : listaPerfisDePagamento.payment_profiles) {

                    if(vindiId == perfil.customer.id) continue;
    
                    ControleAdimplenciaVindiUseCase controleAdimplenciaVindiUseCase = new ControleAdimplenciaVindiUseCase();
           
                    adimplente = controleAdimplenciaVindiUseCase.consultar(perfil.customer.id);

                    if(!adimplente){

                        Opportunity oportunidadeParaAtualizar = new Opportunity();
                        oportunidadeParaAtualizar.Id = oportunidadeId;
                        oportunidadeParaAtualizar.StageName = OpportunityPickListsValues.PENDENTE;
                        oportunidadeParaAtualizar.Motivo_da_Pendencia__c = OpportunityPickListsValues.METODO_DE_PAGAMENTO;
                        oportunidadeParaAtualizar.Bypass_Validacao__c = true;
                        oportunidadeParaAtualizar.Descricao_de_Pendencia__c = 'Método de pagamento cadastrado não autorizado pela análise de crédito';
                        oportunidadeParaAtualizar.Parecer_do_Analista__c = OpportunityPickListsValues.COM_PENDENCIAS;
                        update oportunidadeParaAtualizar;
                        return;
                    }
                }

            }else {
                atualizarOportunidadeErroValidacao =  true;
            }
        }else {
            atualizarOportunidadeErroValidacao =  true;
        }

        if(atualizarOportunidadeErroValidacao){
            Opportunity oportunidadeParaAtualizar = new Opportunity();
                        oportunidadeParaAtualizar.Id = oportunidadeId;
                        oportunidadeParaAtualizar.Bypass_Validacao__c = true;
                        oportunidadeParaAtualizar.Descricao_de_Pendencia__c = 'Não foi possível validar a adimplência do cartão de crédito na Vindi. Realizar validação manual!';
                        oportunidadeParaAtualizar.Parecer_do_Analista__c = OpportunityPickListsValues.COM_PENDENCIAS;
                        update oportunidadeParaAtualizar;
        }else {
            System.enqueueJob(new EnvioBiometriaFacialUseCase(oportunidade));
        }
    }


    private Boolean devePassarPeloFluxo(Opportunity oportunidade){
        return oportunidade.Amount != null
            && oportunidade.StageName == OpportunityPickListsValues.ANALISE_CREDITO
            && oldRecordMap.get(oportunidade.Id).StageName != OpportunityPickListsValues.ANALISE_CREDITO
            && oportunidade.Limite_de_Credito__c != null
            && ( 
                (oportunidade.Forma_de_Pagamento__c == OpportunityPickListsValues.CARTAO_CREDITO && oportunidade.IdVindiPerfilPagamento__c != null) 
                || 
                (oportunidade.Forma_de_Pagamento__c != OpportunityPickListsValues.CARTAO_CREDITO) 
               )
            && (
                oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO
                ||  
                oportunidade.Tipo_da_Oportunidade__c == OpportunityPickListsValues.REATIVACAO
            );
    }
}