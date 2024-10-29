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
            oportunidade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
            deveAtualizarOportunidade = true;
            return deveAtualizarOportunidade;
        }else {

            switch on oportunidade.Forma_de_Pagamento__c {

                when OpportunityPickListsValues.BB_REALIZA {
                    oportunidade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
                    deveAtualizarOportunidade = true;
                    return deveAtualizarOportunidade;
                }
                when OpportunityPickListsValues.PIX {
                    oportunidade.Carencia__c = '1 parcela';
                    deveAtualizarOportunidade = true;
                }
                when OpportunityPickListsValues.CARTAO_CREDITO {

                    deveConsultarCartaoNaVindi = true;

                    switch on oportunidade.Recorrencia__c {
                        when OpportunityPickListsValues.ANUAL_CARTAO_CREDITO {
                            oportunidade.Carencia__c = '1 parcela';
                            deveAtualizarOportunidade = true;
                        }
                    }
                }
            }

            if(deveConsultarCartaoNaVindi){
                validarAdimplenciaNoCartao(oportunidade.Id);
            }else {
                // BIOMETRIA
            }
            return deveAtualizarOportunidade;
        }
    }

    @future (callout = true)
    private void validarAdimplenciaNoCartao(String oportunidadeId){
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

                for (PaymentProfilesResponse perfil : listaPerfisDePagamento.payment_profiles) {

                    if(vindiId == perfil.customer.id) continue;
    
                    ControleAdimplenciaVindiUseCase controleAdimplenciaVindiUseCase = new ControleAdimplenciaVindiUseCase();
           
                    Boolean adimplente = controleAdimplenciaVindiUseCase.consultar(perfil.customer.id);

                    if(!adimplente){

                        Opportunity oportunidade = new Opportunity();
                        oportunidade.Id = oportunidadeId;
                        oportunidade.StageName = OpportunityPickListsValues.PENDENTE;
                        oportunidade.Motivo_da_Pendencia__c = OpportunityPickListsValues.METODO_DE_PAGAMENTO;
                        oportunidade.Bypass_Validacao__c = true;
                        oportunidade.Descricao_de_Pendencia__c = 'Método de pagamento cadastrado não autorizado pela análise de crédito';
                        oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.COM_PENDENCIAS;
                        update oportunidade;
                        break;
                    }
                }

            }else {
                atualizarOportunidadeErroValidacao =  true;
            }
        }else {
            atualizarOportunidadeErroValidacao =  true;
        }

        if(atualizarOportunidadeErroValidacao){
            Opportunity oportunidade = new Opportunity();
                        oportunidade.Id = oportunidadeId;
                        oportunidade.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
                        oportunidade.Bypass_Validacao__c = true;
                        oportunidade.Description = 'Ocorreu um erro ao tentar validar a adimplência do cartão de crédito na Vindi. Realizar validação manual!';
                        oportunidade.Parecer_do_Analista__c = OpportunityPickListsValues.COM_PENDENCIAS;
                        update oportunidade;
        }else {
            // BIOMETRIA;
        }
    }


    private Boolean devePassarPeloFluxo(Opportunity oportunidade){
        return oportunidade.Amount != null 
            && oldRecordMap.get(oportunidade.Id).Amount == null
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