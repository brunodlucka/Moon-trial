public class WebHookFaturaCanceladaUseCase implements IWebHookActionUseCase {
    
    private UserRepository useRepo;
    private CaseRepository caseRepo;
    private Data data;
    Log log;
    
    public WebHookFaturaCanceladaUseCase() {
        this.log = new Log();
        this.caseRepo = new CaseRepository();
        this.useRepo = new UserRepository();
    }

    public void execute(WebHookData webhookData) {
        System.debug('WebHookFaturaCanceladaUseCase: execute');
        data = (Data)Json.deserialize(webhookData.event.data, Data.class);
        System.debug('WebHookFaturaCanceladaUseCase: faturaId = ' + data.bill.id);
        
        Case casoAberto = caseRepo.obterCasoDeCobrancaManualViaIdFatura(data.bill.id);
        
        if(casoAberto == null){return;}

        System.debug('WebHookFaturaCanceladaUseCase: casoAberto = ' + casoAberto.Id);

        User usuario = casoPossuiUmUsuarioDeProprietario(casoAberto);
        if(usuario == null){
            usuario = useRepo.obterUsuarioParaFinalizarCaso();
        }
        casoAberto.Status = CasePickListsValues.FINALIZADO;
        casoAberto.Caso_finalizado_pelo_webhook__c = true;
        casoAberto.OwnerId = usuario.id;
        casoAberto.Motivo_da_finalizacao__c = CasePickListsValues.MOTIVO_FINALIZACAO_FATURA_CANCELADA;

        this.log.add(LogTipo.WEBHOOK_FATURA_CANCELADA, JSON.serialize(data), '');
        this.log.setCasoId(casoAberto.Id);
        this.log.setContaId(casoAberto.AccountId);
        this.log.salvar();

        caseRepo.atualizar(casoAberto);
        
    }

    public User casoPossuiUmUsuarioDeProprietario(Case casoAbertoDeInadimplencia) {
        List<User> usuarios = [SELECT ID FROM User WHERE Id =: casoAbertoDeInadimplencia.OwnerId];
        if(usuarios.isEmpty()) {
            return null;
        }else{
            return usuarios[0];
        }
    }
    

    public class Data {
        public Bill bill;
    }

    public class Bill {
        public String id { get; set; }
        public String code { get; set; }
        public String status { get; set; }
    }

}