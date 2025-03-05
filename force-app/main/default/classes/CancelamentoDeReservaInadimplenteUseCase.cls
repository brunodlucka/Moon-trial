public without sharing class CancelamentoDeReservaInadimplenteUseCase {

    List<Case> casos;
    List<Case> casosAtribuidos;
    Map<Id, Case> casosAntigosMap;
    CaseRepository caseRepo;
    ResgateRepository resgateRepo;
    AdministracaodeAssuntosRepository assuntosRepo;
    ContactRepository contactRepo;
    Administracao_de_Assuntos__c assunto;
    
    public CancelamentoDeReservaInadimplenteUseCase(List<Case> casos, Map<Id, Case> casosAntigosMap) {
    	this.casos = casos;
        this.casosAtribuidos = new List<Case>();
        this.casosAntigosMap = casosAntigosMap;
        this.caseRepo = new CaseRepository();
        this.resgateRepo = new ResgateRepository();
        this.assuntosRepo = new AdministracaodeAssuntosRepository();
        this.contactRepo = new ContactRepository();
        this.assunto = assuntosRepo.obterPorIdExterno('AS-0102');
    }

    public void executar() {

        for (Case caso : casos) {

            if (caso.RecordTypeId == CasoTipoDeRegistro.COBRANCA && caso.Assunto__c != assunto.Id) {

                if (casosAntigosMap == null) {

                    casosAtribuidos.add(caso);

                } else {

                    Case casoAntigo = casosAntigosMap.get(caso.Id);

                    if (novaCobrancaSendoAgregada(caso, casoAntigo) && !possuiCasoDeCancelamentoDeReserva(caso.AccountId)) {
                        casosAtribuidos.add(caso);
                    }
                }
            }            
        }

        if(casosAtribuidos.size() > 0)	{
            criarCasosDeCancelamentoDeReserva();
        }
    }

    public Boolean novaCobrancaSendoAgregada(Case caso, Case casoAntigo) {
        if(caso.Ids_Faturas_Inadimplentes_Vindi__c?.length() > casoAntigo.Ids_Faturas_Inadimplentes_Vindi__c?.length()) {
            return true;
        } else {
            return false;
        }
    }

    public Boolean possuiCasoDeCancelamentoDeReserva(Id contaId) {
        Case caso = caseRepo.obterCasoDeCancelamentoDeReservaEmAberto(contaId);
        return caso != null ? true : false;
    }

    public void criarCasosDeCancelamentoDeReserva() {
        
        Set<Id> contasIds = new Set<Id>();
        Map<String,Protocolo__c> protocoloMap = new Map<String,Protocolo__c>();
        List<Case> casosParaInserir = new List<Case>();
        Map<String,Case> casosMap = new Map<String,Case>();

        for (Case caso : casosAtribuidos) {
            contasIds.add(caso.AccountId);
        }

        Id filaId = new FilaRepository().obterFila('Fila Cobrança', 'Case').QueueId;

        List<Resgate__c> resgates = resgateRepo.obterResgateClubeMontrealConfirmada(contasIds);

        Datetime dataMinima = System.today().addDays(7);
        Datetime dataMaxima = System.today().addDays(38);

        for (Resgate__c resgate : resgates) {

            if (resgate.Check_in__c != null && resgate.Check_in__c > dataMinima && resgate.Check_in__c < dataMaxima) {

                Protocolo__c protocoloInadimplencia = new Protocolo__c();
                protocoloInadimplencia.Conta__c = resgate.Conta__r.Id;
                protocoloMap.put(resgate.Conta__r.Id, protocoloInadimplencia);

                Case casoCancelamentoDeReserva   = new Case();

                casoCancelamentoDeReserva.Status                  = CasePickListsValues.NOVO;
                casoCancelamentoDeReserva.Origin                  = CasePickListsValues.AUTOMATICO;
                casoCancelamentoDeReserva.Tipo_de_atendimento__c  = CasePickListsValues.ATIVO;
                casoCancelamentoDeReserva.Categoria__c            = CasePickListsValues.AUTOMATICO;
                casoCancelamentoDeReserva.RecordTypeId            = CasoTipoDeRegistro.COBRANCA;
                casoCancelamentoDeReserva.Assunto__c              = assunto.Id;
                casoCancelamentoDeReserva.AccountId               = resgate.Conta__r.Id;
                casoCancelamentoDeReserva.OwnerId                 = filaId;
                casoCancelamentoDeReserva.Resgate__c              = resgate.Id;

                casosParaInserir.add(casoCancelamentoDeReserva);                
            }
        }

        Map<String, Contact> contatoMap = contactRepo.obterMapPorIdsConta(contasIds);
        List<Case> casosAbertos = caseRepo.obterCasosNaoFinalizadosCobrancaManualPor(contasIds);

        for(Case caso : casosAbertos) {
            casosMap.put(caso.AccountId, caso);
        }

        try {
            new ProtocoloRepository().cadastrar(protocoloMap.values());

            for(Case caso : casosParaInserir){

                if(contatoMap != null) {
                    caso.ContactId = contatoMap.get(caso.AccountId)?.Id;   
                }

                if(casosMap.get(caso.AccountId) != null) {
                    caso.Protocolo__c = casosMap.get(caso.AccountId).Protocolo__c;
                    caso.OwnerId      = casosMap.get(caso.AccountId).OwnerId;
                }

                caso.Protocolo__c = caso.Protocolo__c == null ? protocoloMap.get(caso.AccountId)?.Id : caso.Protocolo__c;                
            }

            caseRepo.cadastrar(casosParaInserir);

        } catch (Exception ex) {
            Log log = new Log();
            log.excecao(ex);
        }
    }
}