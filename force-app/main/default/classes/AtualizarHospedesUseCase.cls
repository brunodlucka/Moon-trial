public without sharing class AtualizarHospedesUseCase {
	private HospedeRepository hospedeRepository;
    private AdministracaodeAssuntosRepository administracaodeAssuntosRepository;
    private UserRepository userRepository;
    private ContactRepository contactRepository;
    private CaseRepository caseRepository;
    private ProtocoloRepository protocoloRepository;
    private CaseFactory caseFactory;
    private AlterarReservaOmnibeesUseCase alterarReservaOmnibeesUseCase;
    private Log log;

    public AtualizarHospedesUseCase() {
        this.hospedeRepository = new HospedeRepository();
        this.administracaodeAssuntosRepository = new AdministracaodeAssuntosRepository();
        this.userRepository = new UserRepository();
        this.protocoloRepository = new ProtocoloRepository();
        this.caseRepository = new CaseRepository();
        this.contactRepository = new ContactRepository();
        this.caseFactory = new CaseFactory();
        this.log = new Log();
        this.alterarReservaOmnibeesUseCase = new AlterarReservaOmnibeesUseCase(new DisponibilidadeHoteisOmnibeesCallout(log), 
                                                                                  new ObterReservaOmnibeesCallout(log), 
                                                                                  new AlterarReservaOmnibeesCallout(log));
    }
    
    public String atualizar(AlterarReservaOmnibeesUseCase.Entrada entrada, Id idResgate, Boolean isComunity) {
        List<Hospede__c> hospedesAtualizados = new List<Hospede__c>();
        
        AlterarReservaOmnibeesCallout.Entrada entradaParaEfetivacaoDaAlteracao = alterarReservaOmnibeesUseCase.iniciarAlteracao(entrada);
        Boolean confirmarAlteracao = true;
        alterarReservaOmnibeesUseCase.confirmarOuCancelarAlteracao(entradaParaEfetivacaoDaAlteracao, confirmarAlteracao);

        // Obtem lista de Hospedes envolvidos
        List<Hospede__c> hospedesParaAtualizar = hospedeRepository.obterPor(idResgate, entrada.hospedeASairDaReserva);
        
        if(isComunity) {
            Id contaId = userRepository.obterUsuarioLogado().AccountId;
            Contact contato = contactRepository.obterContatoPrincipalDa(contaId);
            Protocolo__c protocolo = geraProtocolo(contaId, contato);
            this.protocoloRepository.cadastrar(protocolo);
            Administracao_de_Assuntos__c assunto = administracaodeAssuntosRepository.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.ADICIONAR_OU_ALTERAR_HOSPEDES);
            
            Case casoCriado = caseFactory.criarCasoDeAlteracaoHospede(contaId, protocolo.Id, assunto.Id, CasoTipoDeRegistro.GERAL, contato.Id);
            this.caseRepository.cadastrar(casoCriado);
        }
        
        for(Hospede__c hospede : hospedesParaAtualizar){
               	hospede.Name = entrada.hospedeAEntrarDaReserva.get(hospede.Name);
                hospedesAtualizados.add(hospede);
        }
        
        if(!hospedesAtualizados.isEmpty()){
            this.hospedeRepository.atualizar(hospedesAtualizados);
        }
        
        this.log.salvar();
 		return entradaParaEfetivacaoDaAlteracao.numeroDaReserva;
    }

    private static Protocolo__c geraProtocolo(Id contaId, Contact contato) {
        Protocolo__c prot = new Protocolo__c();
        prot.Conta__c = contaId;
        prot.Contato__c = contato.Id;
        prot.Origem__c = ProtocoloPicklistsValues.PORTAL_DO_CLIENTE;
        return prot;
    }
}