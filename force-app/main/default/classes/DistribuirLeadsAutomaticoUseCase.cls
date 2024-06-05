/**
 * UseCase chamada na Trigger de Lead para realizar distruibição automática de Leads utilizando critérios de eficiência (PBI #7555). 
 * Autor: Leonardo Barão
 * Data: 20/05/2024
 */
public class DistribuirLeadsAutomaticoUseCase {
    static final String DIVISAO = 'Inside sales';
    static final Decimal PORCENTAGEM_LIMITE_TAREFAS_FUTURAS = 10;

    Map<Id, Lead> oldRecordMap;
    List<Lead> newRecordList;

    public DistribuirLeadsAutomaticoUseCase(Map<Id, Lead> oldRecordMap, List<Lead> newRecordList) {
        this.oldRecordMap = oldRecordMap;
        this.newRecordList = newRecordList;
    }

    public void executar() {
        for (Lead lead : this.newRecordList) {
            if (distribuirLeadAutomaticamente(lead)) {
                distribuirLeadAsync(lead.Id);
            }
        }
    }

    @future(callout=false)
    public static void distribuirLeadAsync(Id leadId) {
        new DistribuirLeadAutomatico(leadId).iniciar();
    }

    private Boolean distribuirLeadAutomaticamente(Lead lead) {
        return lead.DistribuicaoAutomatica__c && (this.oldRecordMap == null ||
                                                  !this.oldRecordMap.containsKey(lead.Id) || 
                                                  !this.oldRecordMap.get(lead.Id).DistribuicaoAutomatica__c);  
    }

    public class DistribuirLeadAutomatico {
        Id leadId;
        Log log;

        UserRepository userRepo;
        LeadRepository leadRepo;
        TaskRepository taskRepo;

        Set<Id> setUsuariosInsideSales;
        Map<Id, Decimal> mapQtdLeadsAbertosPorUsuario;
        Map<Id, Datetime> mapLeadMaisAntigoPorUsuario;
        Map<Id, Decimal> mapQtdLeadsAbertosSemTarefasFuturasPorUsuario;

        public DistribuirLeadAutomatico(Id leadId) {
            this.leadId = leadId;
            this.log = new Log();
            this.userRepo = new UserRepository();
            this.leadRepo = new LeadRepository();
            this.taskRepo = new TaskRepository();

            this.setUsuariosInsideSales = new Set<Id>();
            this.mapQtdLeadsAbertosPorUsuario = new Map<Id, Decimal>();
            this.mapLeadMaisAntigoPorUsuario = new Map<Id, Datetime>();
            this.mapQtdLeadsAbertosSemTarefasFuturasPorUsuario = new Map<Id, Decimal>();
        }

        public void iniciar() {
            try {
                obterUsuariosInsideSales();
                montarMapasDeLead();
                desprezarUsuariosInelegiveis();
                atribuirNovoProprietario();
            } catch (Exception ex) {
                System.debug('Exception DistribuirLeadsAutomaticoUseCase: ' + 'Message: ' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString()); 
                this.log.excecao(ex);             
            }
        }

        private void obterUsuariosInsideSales() {
            this.setUsuariosInsideSales = (new Map<Id, User>(this.userRepo.obterUsuariosAtivosPorDivisao(DIVISAO))).keySet().clone();
            System.debug('Usuários Inside Sales: ' + JSON.serializePretty(this.setUsuariosInsideSales));
        }

        private void montarMapasDeLead() {
            AggregateResult[] aggResults = this.leadRepo.obterTotalDeLeadsEmAbertoPorProprietario(this.setUsuariosInsideSales, this.leadId);

            for (AggregateResult aggResult : aggResults) {                
                Id ownerId = (Id) aggResult.get('OwnerId');
                Decimal totalLeads = (Decimal) aggResult.get('Total');
                Datetime dataLeadMaisAntigo = (Datetime) aggResult.get('DataLeadMaisAntigo');
                
                this.mapQtdLeadsAbertosPorUsuario.put(ownerId, totalLeads);
                this.mapLeadMaisAntigoPorUsuario.put(ownerId, dataLeadMaisAntigo);
            }

            System.debug('Total de Leads por Usuário: ' + JSON.serializePretty(this.mapQtdLeadsAbertosPorUsuario));
            System.debug('Lead mais antigo por Usuário: ' + JSON.serializePretty(this.mapLeadMaisAntigoPorUsuario));
        }

        private void desprezarUsuariosInelegiveis() {
            AggregateResult[] aggResults = this.leadRepo.obterTotalDeLeadsEmAbertoSemTarefaFuturaPorProprietario(this.setUsuariosInsideSales, this.leadId);

            for (AggregateResult aggResult : aggResults) {
                Id ownerId = (Id) aggResult.get('OwnerId');
                Decimal totalLeadsSemTarefa = (Decimal) aggResult.get('Total');
                Decimal totalLeads = this.mapQtdLeadsAbertosPorUsuario.get(ownerId) ?? 0;

                // despreza usuarios que possuem mais de 10% de leads em aberto sem tarefas futuras
                if (totalLeadsSemTarefa / totalLeads * 100 > PORCENTAGEM_LIMITE_TAREFAS_FUTURAS) {
                    this.setUsuariosInsideSales.remove(ownerId);

                    System.debug(String.format('Removendo usuário {0} por exceder 10% de leads sem tarefas futuras. Total leads: {1}. Total leads sem tarefa futura: {2}', 
                                                new String[] { ownerId, String.valueOf(totalLeads), String.valueOf(totalLeadsSemTarefa) }));
                }

                this.mapQtdLeadsAbertosSemTarefasFuturasPorUsuario.put(ownerId, totalLeadsSemTarefa);
            }

            System.debug('Total de leads sem tarefas futuras por Usuário: ' + JSON.serializePretty(this.mapQtdLeadsAbertosSemTarefasFuturasPorUsuario));
        }

        private void atribuirNovoProprietario() {
            Id novoOwnerId;
            List<LeadEficiente> listLeadEficiente = new List<LeadEficiente>();

            for (Id userId : this.setUsuariosInsideSales) {
                LeadEficiente leadEficiente = new LeadEficiente(
                    userId,
                    this.mapQtdLeadsAbertosPorUsuario.get(userId) ?? 0,
                    this.mapLeadMaisAntigoPorUsuario.get(userId) ?? Datetime.now()
                );

                listLeadEficiente.add(leadEficiente);
            }

            if (!listLeadEficiente.isEmpty()) {
                listLeadEficiente.sort();
                novoOwnerId = listLeadEficiente[0].ownerId;
                
                System.debug('Ordenação pela eficiência: ' + JSON.serializePretty(listLeadEficiente));
            } else {
                novoOwnerId = new FilaRepository().obterFila('Fila Leads Disponíveis').QueueId;
            }

            Lead lead = new Lead(
                Id = this.leadId,
                OwnerId = novoOwnerId
            );

            this.leadRepo.atualizar(lead);
        }
    }

    public class LeadEficiente implements Comparable {
        public Id ownerId;
        public Decimal totalLeadsEmAberto;
        public Datetime dataLeadMaisAntigo;
        
        public LeadEficiente(Id ownerId, Decimal totalLeadsEmAberto, Datetime dataLeadMaisAntigo) {
            this.ownerId = ownerId;
            this.totalLeadsEmAberto = totalLeadsEmAberto;
            this.dataLeadMaisAntigo = dataLeadMaisAntigo;
        }
        
        public Integer compareTo(Object compareTo) {
            LeadEficiente compareToLead = (LeadEficiente) compareTo;

            if (this.totalLeadsEmAberto > compareToLead.totalLeadsEmAberto) { return 2; }

            if (this.totalLeadsEmAberto == compareToLead.totalLeadsEmAberto) {
                if (this.dataLeadMaisAntigo > compareToLead.dataLeadMaisAntigo) { return 1; }
                return 0;
            }

            return -1;        
        }
    }
}