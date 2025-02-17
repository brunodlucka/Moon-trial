/**
 * UseCase utilizada para persistir os objetos do SF relacionados ao Upgrade de assinatura.
 * Essa UseCase tem a finalidade de realizar a execução via usuário de integração por conta das permissões no CPQ.
 * Autor: Leonardo Barão
 * Data: 28/01/2025
 */
public class UpgradePlanoComunidadeUseCase {
    UpgradePlanoAbstract.UpgradePlanoParametros parametros;
    Log log;

    StatusOportunidadeUpgradeEnum statusOpUpgrade;

    Account contaUpgrade;
    AccountRepository accountRepo;

    UpgradePlanoCommunityCallout upgradePlanoCallout;

    public UpgradePlanoComunidadeUseCase(UpgradePlanoAbstract.UpgradePlanoParametros parametros) {
        this.parametros = parametros;
        this.log = new Log();

        this.upgradePlanoCallout = new UpgradePlanoCommunityCallout(this.log);
        this.accountRepo = new AccountRepository();
    }

    public String iniciarProcessosPorIntegracao() {
        String response = '';

        try {
            response = this.upgradePlanoCallout.upgrade(this.parametros);
        } catch (Exception ex) {
            response = StatusOportunidadeUpgradeEnum.ERRO.name();
            this.log.excecaoSemSalvar(ex);
        } finally {
            this.log.setContaId(this.parametros.contaId);
            this.log.salvar();
        }

        return response;
    }    

    public void executar() {
        try {
            atualizarRetornoStatusOportunidadeUpgrade();

            String jsonParams = JSON.serialize(this.parametros);
            realizarOperacoesSalesforceAsync(jsonParams);
        } catch (Exception e) {
            this.statusOpUpgrade = StatusOportunidadeUpgradeEnum.ERRO;
            throw e;
        }
    }

    private void atualizarRetornoStatusOportunidadeUpgrade() {
        Account acc = this.accountRepo.obterPorId(this.parametros.contaId);
        this.contaUpgrade = acc != null ? acc : new Account();

        if (clienteEstaEmProcessoDeMarcacaoDeReserva()) { 
            throw new GenericException('Não foi possível concluir o upgrade. Cliente está em processo de marcação de reserva.'); 
        }

        if (obterValorLiquidoUnitarioPlanoUpgrade() <= this.contaUpgrade.Limite_Credito_Disponivel__c &&
            Date.today() <= this.contaUpgrade.Data_Ulitma_Analise_Credito__c.addYears(2)) { 
                this.statusOpUpgrade = StatusOportunidadeUpgradeEnum.FECHADO_GANHO;
        } else {
            this.statusOpUpgrade = StatusOportunidadeUpgradeEnum.ANALISE_CREDITO;
        }
    }

    @future(callout=false)
    public static void realizarOperacoesSalesforceAsync(String jsonParams) {
        UpgradePlanoAbstract.UpgradePlanoParametros objParams = (UpgradePlanoAbstract.UpgradePlanoParametros) JSON.deserialize(jsonParams, UpgradePlanoAbstract.UpgradePlanoParametros.class);
        new UpgradePlanoComunidade(objParams).executar();
    }

    private Boolean clienteEstaEmProcessoDeMarcacaoDeReserva() {
        return this.contaUpgrade.Marcacao_De_Reserva_Em_Processamento__c;
    }

    private Decimal obterValorLiquidoUnitarioPlanoUpgrade() {
        Decimal totalCiclosNovoPlano = this.parametros.totalCiclos - this.parametros.cicloAtual;
        return this.parametros.mensalidadePlanoUpgrade * totalCiclosNovoPlano;
    }

    public String obterRetornoStatusOportunidadeUpgrade() {
        return this.statusOpUpgrade == null ? StatusOportunidadeUpgradeEnum.ERRO.name() : this.statusOpUpgrade.name();
    }

    public class UpgradePlanoComunidade extends UpgradePlanoAbstract {
        Protocolo__c protocoloUpgrade;
        ProtocoloRepository protocoloRepo;
        AdministracaodeAssuntosRepository admRepo;

        private final String ERRO_UPGRADE = 'Não foi possível finalizar o upgrade do seu plano. Tente novamente ou entre em contato com a nossa central de atendimento.';

        public UpgradePlanoComunidade(UpgradePlanoAbstract.UpgradePlanoParametros parametros) {
            super(parametros);
            this.protocoloRepo = new ProtocoloRepository();
            this.admRepo = new AdministracaodeAssuntosRepository();
        }

        public override void executar() {
            Savepoint sp = Database.setSavepoint();
            try {
                obterObjetos();
                sinalizarAtivosEmProcessamento();      
                criarProtocolo();
                criarCaso();
                criarOportunidade(true);
                criarCotacao();
                criarLinhasDeCotacao();
            } catch (Exception ex) {
                System.debug('Exception UpgradeComunidadeUseCase >>> ' + ex.getMessage());
                System.debug(ex.getStackTraceString());
                Database.rollback(sp);
                this.log.excecaoSemSalvar(ex);
                this.log.setContaId(this.parametros?.contaId);
                this.log.salvar();

                notificarUsuarioFalhaUpgrade();
            }
        }

        private void criarProtocolo() {
            Protocolo__c pr = new Protocolo__c();
    
            pr.Origem__c = ProtocoloPicklistsValues.PORTAL_DO_CLIENTE;
            pr.Conta__c = this.parametros.contaId;
            pr.Contato__c = this.contatoPrincipal.Id;
    
            this.protocoloUpgrade = (Protocolo__c) this.protocoloRepo.cadastrar(pr);
        }
    
        private void criarCaso() {
            Case caso = new Case();
    
            caso.Protocolo__c = this.protocoloUpgrade.Id;
            caso.Categoria__c = CasePickListsValues.SOLICITACAO;
            caso.Tipo_de_atendimento__c = CasePickListsValues.RECEPTIVO;
            caso.Priority = CasePickListsValues.PRIORIDADE_MEDIA;
            caso.ContactId = this.contatoPrincipal.Id;
            caso.AccountId = this.parametros.contaId;
            caso.Assinatura__c = this.assinaturaAtual.Id;
            caso.Credito__c = this.parametros.credito;
            caso.Saldo_Final__c = this.parametros.credito;
            caso.RecordTypeId = CasoTipoDeRegistro.MANUTENCAO_ASSINATURA;
    
            Administracao_de_Assuntos__c admAssunto = this.admRepo.obterPorIdExterno('AS-0003');
            caso.Assunto__c = admAssunto?.Id != null ? admAssunto.Id : null;
    
            this.casoUpgrade = (Case) this.caseRepo.cadastrar(caso);
        }

        private void notificarUsuarioFalhaUpgrade() {
            try {
                CustomNotificationType notificationType = [SELECT Id FROM CustomNotificationType WHERE DeveloperName = 'Retorno_upgrade_plano'];
        
                Messaging.CustomNotification notification = new Messaging.CustomNotification();
                notification.setTitle('Upgrade de plano');
                notification.setBody(ERRO_UPGRADE);
                notification.setNotificationTypeId(notificationType.Id);
                notification.setTargetId('000000000000000AAA'); // fake ID para o cliente não ser redirecionado para uma página inválida.

                User user = new UserRepository().obterUsuarioPeloIdDaConta(this.parametros.contaId);
                notification.send(new Set<String> { user.Id });
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
                this.log.setContaId(this.parametros.contaId);
                this.log.salvar();
            }
        }
    }
}