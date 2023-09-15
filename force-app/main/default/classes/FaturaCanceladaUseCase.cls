public class FaturaCanceladaUseCase extends FaturaCanceladaUseCaseAbstract {
    
    private UserRepository useRepo;
    private CaseRepository caseRepo;
    Log log;
    
    public FaturaCanceladaUseCase() {
        this.log = new Log();
        this.caseRepo = new CaseRepository();
        this.useRepo = new UserRepository();
    }

    public override void execute(Data data) {
        System.debug('FaturaCanceladaUseCase: execute');
        System.debug('FaturaCanceladaUseCase: faturaId = ' + data.bill.id);
        
        Case casoAberto = caseRepo.obterCasoDeCobrancaManualViaIdFatura(data.bill.id);
        
        if(casoAberto == null){return;}

        System.debug('FaturaCanceladaUseCase: casoAberto = ' + casoAberto.Id);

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

}