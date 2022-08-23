public class WebhookFaturaPagaRecorrente implements IWebhookFaturaPaga{
    private CaseRepository caseRepo;
    private UserRepository useRepo;
    Log log;
    public WebhookFaturaPagaRecorrente() {
        this.caseRepo = new CaseRepository();
        this.useRepo = new UserRepository();
        this.log = new Log();
    }

    public void execute(WebHookFaturaPagaUseCase.Data data) {
        Case casoAbertoDeInadimplencia = caseRepo.obterCasoDeInadimplenciaViaIdFatura(data.bill.id);
        if(casoAbertoDeInadimplencia == null){return;}

        User usuario = casoPossuiUmUsuarioDeProprietario(casoAbertoDeInadimplencia);
        if(usuario == null){
            usuario = useRepo.obterUsuarioParaFinalizarCaso();
        }
        casoAbertoDeInadimplencia.Status = CasePickListsValues.FINALIZADO;
        casoAbertoDeInadimplencia.Caso_finalizado_pelo_webhook__c = true;
        casoAbertoDeInadimplencia.OwnerId = usuario.id;
        this.log.add(LogTipo.WEBHOOK_FATURA_PAGA, JSON.serialize(data), '');

        caseRepo.atualizar(casoAbertoDeInadimplencia);
        this.log.salvar();
    }

    public User casoPossuiUmUsuarioDeProprietario(Case casoAbertoDeInadimplencia) {
        List<User> usuarios = [SELECT ID FROM User WHERE Id =: casoAbertoDeInadimplencia.OwnerId];
        if(usuarios.isEmpty()) {
            return null;
        }else{
            return usuarios[0];
        }
    }
}