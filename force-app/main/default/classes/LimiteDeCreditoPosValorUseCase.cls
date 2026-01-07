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
                Opportunity oportunidadeParaAtualizar = calcularNovaCarencia(oportunidade);
                if(oportunidadeParaAtualizar != null) oportunidadesParaAtualizar.add(oportunidadeParaAtualizar);
            }
        }

        if(oportunidadesParaAtualizar.size() > 0) update oportunidadesParaAtualizar;

    }

    private Opportunity calcularNovaCarencia(Opportunity oportunidade){

        ParametrosLimiteDeCredito__mdt pLimiteDeCredito = ParametrosLimiteDeCredito__mdt.getInstance('LimiteDeCreditoPadrao');
        Boolean deveConsultarCartaoNaVindi = false;
        Boolean deveAtualizarOportunidade  = false;
        Boolean deveEnviarBiometria = (oportunidade.Biolink__c == null);
        Boolean origemSite = oportunidade.Origem_da_Oportunidade__c == OpportunityPickListsValues.SITE;
        Opportunity oportunidadeParaAtualizar = new Opportunity();
        oportunidadeParaAtualizar.id = oportunidade.Id;
        Integer variacaoLimiteVsCotacao =  (Integer) ((oportunidade.Amount - oportunidade.Limite_de_Credito__c) / oportunidade.Limite_de_Credito__c * 100);
        Boolean amountMaiorQueLimite = variacaoLimiteVsCotacao > 0;

        // variação de valores: abaixo de -50%, entre -50% e -20%, entre -20% e 0%, entre 0% e 15%, entre 15% e 50%, entre 50% e 100%, e acima de 100%
        if (variacaoLimiteVsCotacao <= -50) { 
            oportunidadeParaAtualizar.Limite_de_Credito__c = oportunidade.Amount * pLimiteDeCredito.AcrescimoDeLimite__c;
            oportunidadeParaAtualizar.Carencia__c = OpportunityPickListsValues.UMA_PARCELA;
            deveAtualizarOportunidade = true;
        } else if(variacaoLimiteVsCotacao <= -20){
            oportunidadeParaAtualizar.Carencia__c = calcularCarenciaPicklist(oportunidade.Carencia__c, -1);
            oportunidadeParaAtualizar.Limite_de_Credito__c = oportunidade.Amount * pLimiteDeCredito.AcrescimoDeLimite__c;
            deveAtualizarOportunidade = true;
        } else if(variacaoLimiteVsCotacao <= 0){
            oportunidadeParaAtualizar.Limite_de_Credito__c = oportunidade.Amount * pLimiteDeCredito.AcrescimoDeLimite__c;
            deveAtualizarOportunidade = true;
        } else if(variacaoLimiteVsCotacao <= 15){
            oportunidadeParaAtualizar.Limite_de_Credito__c = oportunidade.Amount;
            deveAtualizarOportunidade = true;
        } else if(variacaoLimiteVsCotacao <= 50){
            oportunidadeParaAtualizar.Limite_de_Credito__c = oportunidade.Amount;
            oportunidadeParaAtualizar.Carencia__c = calcularCarenciaPicklist(oportunidade.Carencia__c, 1);
            deveAtualizarOportunidade = true;
        } else if(variacaoLimiteVsCotacao <= 100){
            oportunidadeParaAtualizar.Limite_de_Credito__c = oportunidade.Amount;
            oportunidadeParaAtualizar.Carencia__c = OpportunityPickListsValues.SEIS_PARCELAS;
            deveAtualizarOportunidade = true;
        } else {
            deveEnviarBiometria = false;
            deveAtualizarOportunidade = true;
            oportunidadeParaAtualizar.Parecer_do_Analista__c = OpportunityPickListsValues.COM_PENDENCIAS;
            oportunidadeParaAtualizar.Descricao_de_Pendencia__c = 'Valor da oportunidade excede significamente o Limite de Crédito. Oportunidade direcionada para Análise de Crédito Manual.';
        }

        if(!amountMaiorQueLimite){
            switch on oportunidade.Forma_de_Pagamento__c.toUpperCase() {
    
                when 'BB REALIZA' {
                    deveEnviarBiometria = false;
                    if(!origemSite) oportunidadeParaAtualizar.Descricao_de_Pendencia__c = 'Método de Pagamento BB Realiza. Oportunidade direcionada para Análise de Crédito Manual.';
                    deveAtualizarOportunidade = true;
    
                }
                when 'PIX' {
    
                    oportunidadeParaAtualizar.Carencia__c = OpportunityPickListsValues.UMA_PARCELA;
                    deveAtualizarOportunidade = true;
    
                }
                when 'CARTÃO DE CRÉDITO' {
    
                    if(!oportunidade.IgnorarAdimplenciaDoCartao__c) deveConsultarCartaoNaVindi = true;
                    if(oportunidade.Recorrencia__c == OpportunityPickListsValues.ANUAL_CARTAO_CREDITO){
                        oportunidadeParaAtualizar.Carencia__c = OpportunityPickListsValues.UMA_PARCELA;
                        deveAtualizarOportunidade = true;
                    }
                }
            }
        }

        if(deveConsultarCartaoNaVindi){
            validarAdimplenciaNoCartao(oportunidade.Id);
        }else {
            if(deveEnviarBiometria) System.enqueueJob(new EnvioBiometriaFacialUseCase(oportunidade));
        }

        if(deveAtualizarOportunidade) return oportunidadeParaAtualizar;
        return null;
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
                    if(perfil.card_expiration != resposta.payment_profile.card_expiration) continue;
    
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
                        oportunidadeParaAtualizar.Tipo_de_Pendencia__c = OpportunityPickListsValues.ANALISE_DE_CREDITO;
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

    public static String calcularCarenciaPicklist(String carenciaAtual, Integer variacao) {
        List<String> carencias = new List<String>{
            OpportunityPickListsValues.UMA_PARCELA,
            OpportunityPickListsValues.TRES_PARCELAS,
            OpportunityPickListsValues.SEIS_PARCELAS
        };

        Integer indexAtual = carencias.indexOf(carenciaAtual);
        if (indexAtual == -1) indexAtual = 0;

        Integer novoIndex = indexAtual + variacao;
        if (novoIndex < 0) novoIndex = 0;
        if (novoIndex >= carencias.size()) novoIndex = carencias.size() - 1;

        return carencias[novoIndex];
    }

    private Boolean devePassarPeloFluxo(Opportunity oportunidade){
        return oportunidade.Amount != null
            && 
                (
                    (oportunidade.StageName == OpportunityPickListsValues.ANALISE_CREDITO && 
                    oldRecordMap.get(oportunidade.Id).StageName != OpportunityPickListsValues.ANALISE_CREDITO) 
                    ||
                    (oportunidade.StageName == OpportunityPickListsValues.ANALISE_CREDITO && 
                    oportunidade.Limite_de_Credito__c != oldRecordMap.get(oportunidade.Id).Limite_de_Credito__c &&
                    oportunidade.Origem_da_Oportunidade__c == OpportunityPickListsValues.SITE)
                )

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