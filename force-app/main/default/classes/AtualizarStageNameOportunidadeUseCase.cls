/**
 * @Author: Bruno Pereira
 * @Descrição: Classe para verificar o limite disponivel do cliente
 **************e atualizar a fase da oportunidade
 * @Data: 13/12/2021
 */
public class AtualizarStageNameOportunidadeUseCase {
    private List<SBQQ__Quote__c> newRecordList;
    private List<Opportunity> listaOportunidadesToUpdate;
    private OpportunityRepository opportunityRepo;
    private AccountRepository accountRepo;
    private List<Account> contasParaAtualizarLimite;

    public AtualizarStageNameOportunidadeUseCase(List<SBQQ__Quote__c> newRecordList) {
        this.newRecordList = newRecordList;
        this.listaOportunidadesToUpdate = new List<Opportunity>();
        this.opportunityRepo = new OpportunityRepository();
        this.accountRepo = new AccountRepository();
        this.contasParaAtualizarLimite = new List<Account>();
    }

    public List<String> getIdsOportunidades(List<SBQQ__Quote__c> quotes) {
        List<String> ids = new List<String>();

        for(SBQQ__Quote__c quote : quotes){
			if(quote.SBQQ__Opportunity2__c != null)
            	ids.add(quote.SBQQ__Opportunity2__c);
        }
        return ids;
    }

    public List<String> getIdsContas(List<SBQQ__Quote__c> quotes) {
        List<String> ids = new List<String>();

        for(SBQQ__Quote__c quote : quotes){
            if(quote.SBQQ__Account__c != null)
                ids.add(quote.SBQQ__Account__c);
        }
        return ids;
    }

    public void executar() {
        List<String> oportunidadesId = getIdsOportunidades(newRecordList);
        List<String> contasId = getIdsContas(newRecordList);       

        if(contasId.isEmpty() || oportunidadesId.isEmpty())
            return;

        Map<Id,Opportunity> opportunitiesMap = new Map<Id,Opportunity>(this.opportunityRepo.obterPorIds(oportunidadesId));
        Map<Id,Account> contasMap = new Map<Id,Account>(this.accountRepo.obterPorIds(contasId));

        for(SBQQ__Quote__c quote : newRecordList) {
            if(quote.SBQQ__Opportunity2__c == null) {return;}

            if (upgradeRealizadoPeloUsuario(quote) && cpqTerminouCalculos(quote)) {
                publicarEventoAprovarCotacao(quote.Id);
                return;
            }

            Opportunity op = opportunitiesMap.get(quote.SBQQ__Opportunity2__c);
            Account conta = contasMap.get(quote.SBQQ__Account__c);

            if((verificarSeTipoDaOportunidadeEIgualAdicaoDeDiarias(op,quote) || verificarSeTipoDaOportunidadeEIgualAntecipacaoDeRenovacao(op, quote)) && cpqTerminouCalculos(quote)) {
                if(cotacaoComValorDentroDoLimiteDoCliente(quote, conta, op) && dataVigenteDaAnaliseDeCredito(conta)) {
                    System.debug('tudo esta dentro do limite do cliente');
                    ganharOportunidade(op, conta, quote, true);
                }else{
                    System.debug('Caiu fora do limite do cliente');
                    passarParaAnaliseDeCredito(op, conta, quote);
                }
                listaOportunidadesToUpdate.add(op);
            }else if(verificarSeTipoDaOportunidadeEIgualUpgradePlano(op, quote)){
                if(cotacaoComValorDentroDoLimiteDoCliente(quote, conta, op) && dataVigenteDaAnaliseDeCredito(conta)) {
                    ganharOportunidade(op, conta, quote, false);
                }else{
                    passarParaAnaliseDeCredito(op, conta, quote);
                }
                listaOportunidadesToUpdate.add(op);
            }
        }
        try {
            if(listaOportunidadesToUpdate.size() > 0) {
                opportunityRepo.atualizar(listaOportunidadesToUpdate);
            }
            if(this.contasParaAtualizarLimite.size() > 0) this.accountRepo.atualizar(this.contasParaAtualizarLimite);
        }catch(Exception e) {
            new Log().excecao(e);
        }
    }

    public Boolean verificarSeTipoDaOportunidadeEIgualAdicaoDeDiarias(Opportunity opt,SBQQ__Quote__c cotacao ) {
        return 
            opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ADESAO_DIARIAS 
            &&
            cotacao.SBQQ__Status__c == QuotePickListsValues.APROVADA 
            && 
            opt.StageName != OpportunityPickListsValues.FECHADOGANHO;
    }

    public Boolean verificarSeTipoDaOportunidadeEIgualUpgradePlano(Opportunity opt, SBQQ__Quote__c cotacao) {
        return 
            opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.UPGRADE_PLANO 
            && 
            cotacao.SBQQ__Status__c == QuotePickListsValues.APROVADA
            && 
            opt.StageName != OpportunityPickListsValues.FECHADOGANHO && opt.StageName != OpportunityPickListsValues.FECHADOPERDIDO;
    }
    
    public Boolean verificarSeTipoDaOportunidadeEIgualAntecipacaoDeRenovacao(Opportunity opt, SBQQ__Quote__c cotacao) {
        return 
            opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ANTECIPACAO_RENOVACAO 
            && 
            cotacao.SBQQ__Status__c == QuotePickListsValues.APROVADA;
    }

    public Boolean cotacaoComValorDentroDoLimiteDoCliente(SBQQ__Quote__c cotacao, Account conta, Opportunity opt) {

        Boolean possuiLimite = cotacao.SBQQ__NetAmount__c <= conta.Limite_Credito_Disponivel__c;

        if(deveAjustarLimite(possuiLimite,opt)){
            Account contaParaAtualizarLimite = new Account();
            contaParaAtualizarLimite.Id = conta.Id;
            contaParaAtualizarLimite.Limite_de_Credito__c = conta.Limite_de_Credito_Utilizado__c + cotacao.SBQQ__NetAmount__c;
            this.contasParaAtualizarLimite.add(contaParaAtualizarLimite);
            return true;
        }
        return possuiLimite;
    }

    private Boolean deveAjustarLimite(Boolean possuiLimite, Opportunity opt){
        return possuiLimite == false && opt.Tipo_da_Oportunidade__c == OpportunityPickListsValues.ANTECIPACAO_RENOVACAO && opt.AdimplenteNaAntecipacaoRenovacao__c == true;
    }

    public Boolean dataVigenteDaAnaliseDeCredito(Account conta) {
        return Date.today() <= conta.Data_Ulitma_Analise_Credito__c.addYears(2);
    }

    public Boolean cpqTerminouCalculos(SBQQ__Quote__c quote) {
        if (Test.isRunningTest()) return true;
        
        return quote.SBQQ__NetAmount__c > 0 && !quote.SBQQ__Uncalculated__c;
    }

    public void ganharOportunidade(Opportunity op, Account conta, SBQQ__Quote__c quote, Boolean contratar) {
        op.Amount = quote.SBQQ__NetAmount__c;
        op.Bypass_Validacao__c = true;
        op.StageName = OpportunityPickListsValues.FECHADOGANHO;
        op.CPF__c = conta.Numero_do_Documento_1__c;
        op.Parecer_do_Analista__c = OpportunityPickListsValues.APROVADO;
        op.SBQQ__Contracted__c = contratar;
    }

    public void passarParaAnaliseDeCredito(Opportunity op, Account conta, SBQQ__Quote__c quote) {
        op.Amount = quote.SBQQ__NetAmount__c;
        op.Bypass_Validacao__c = true;
        op.StageName = OpportunityPickListsValues.ANALISE_CREDITO;
        op.CPF__c = conta.Numero_do_Documento_1__c;
        op.Parecer_do_Analista__c = '';
    }

    private Boolean upgradeRealizadoPeloUsuario(SBQQ__Quote__c quote) {
        // se for uma cotação do tipo upgrade e o save da cotação estiver sendo feito pelo cliente ou atendente, não permite atualizar fase da oportunidade.
        // quando for cotação do tipo upgrade só pode mudar a fase quando for o usuário de processamento automático (evento de plataforma -> Aprovar_cotacao_Event).
        User userAutoProc = new UserRepository().obterUsuarioProcessoAutomatico();
        return quote.SBQQ__Type__c == QuotePickListsValues.UPGRADE && UserInfo.getUserId() != userAutoProc.Id;
    }

    private void publicarEventoAprovarCotacao(Id cotacaoId) {
        Aprovar_cotacao_Event__e event = new Aprovar_cotacao_Event__e();
        event.Cotacao_ID__c = cotacaoId;
        EventBus.publish(event);
    }
}