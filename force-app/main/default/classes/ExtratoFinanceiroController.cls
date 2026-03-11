/**
 * Controller consumida pelo LWC extratoFinanceiro. Esse LWC é utilizado pelo objeto Contrato_Pai__c
 * Essa controller realiza 2 operações:
 * 1 - Gerar PDF do extrato financeiro
 * 2 - Enviar o extrato financeiro por email
 * Autor: Leonardo Barão
 * Data: 11/10/2023
 */
public class ExtratoFinanceiroController {
    public static final String EXCECAO = 'excecao';
    public static CaseFactory caseFactory = new CaseFactory();
    public static ProtocoloFactory protocoloFactory = new ProtocoloFactory();
    public static CaseRepository caseRepository = new CaseRepository();
    public static AdministracaodeAssuntosRepository administracaodeAssuntosRepository = new AdministracaodeAssuntosRepository();
    public static ProtocoloRepository protocoloRepository = new ProtocoloRepository();

    @AuraEnabled
    public static String gerarExtrato(String recordId, Date dataInicio, Date dataFim) {

        Contrato_Pai__c contratoPai = obterContratoPaiQueIniciouController(recordId);

        try {
            PageReference pageRef = Page.ExtratoFinanceiroPdf;
            pageRef.getParameters().put('contaId', contratoPai?.Conta__c);
            pageRef.getParameters().put('nome', contratoPai?.Conta__r?.Name);
            pageRef.getParameters().put('cpf', contratoPai?.Conta__r?.Numero_do_Documento_2__c);
            
            if ((dataInicio != null && dataFim == null) || (dataInicio == null && dataFim != null)) {
                throw new GenericException('Quando for utilizado filtro de data, deve ser informado a data ínicio e data fim');
            }

            if (dataInicio != null) {
                pageRef.getParameters().put('dataInicio', String.valueOf(dataInicio));
                pageRef.getParameters().put('dataFim', String.valueOf(dataFim));
            }

            Blob pagina = !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');

            gerarProtocoloECaso();

            return EncodingUtil.base64Encode(pagina);
        } catch (Exception ex) {
            Log log = new Log();
            log.excecaoSemSalvar(ex);
            log.setContaId(contratoPai?.Conta__c);
            log.salvar();
            return EXCECAO;
        }
    }

    @AuraEnabled
    public static Boolean enviarEmail(String recordId, Date dataInicio, Date dataFim) {
        Contrato_Pai__c contratoPai = obterContratoPaiQueIniciouController(recordId);

        try {
            Account conta = contratoPai.Conta__r;
            EmailExtratoFinanceiro emailExtratoFinanceiro = new EmailExtratoFinanceiro(new EmailExtratoFinanceiro.ExtratoPdf(conta, dataInicio, dataFim));
            emailExtratoFinanceiro.adicionarDestinatario(conta.Email__c);
            gerarProtocoloECaso();
            return emailExtratoFinanceiro.enviar();
        } catch (Exception ex) {
            Log log = new Log();
            log.excecaoSemSalvar(ex);
            log.setContaId(contratoPai?.Conta__c);
            log.salvar();
            System.debug(ex);
            System.debug(ex.getStackTraceString());
            return false;
        }
    }

    @AuraEnabled
    public static boolean isCommunity(){
        Id siteId = Site.getSiteId();
        return siteId != null;
    }

    private static Contrato_Pai__c obterContratoPaiQueIniciouController(Id contratoPaiId) {
        return new ContratoPaiRepository().obterPorIdTodosOsStatus(contratoPaiId);
    }
    private static void gerarProtocoloECaso(){
        User usr = [SELECT Id,ContactId,Contact.AccountId FROM User WHERE Id =: System.UserInfo.getUserId()];
        Administracao_de_Assuntos__c assunto = administracaodeAssuntosRepository.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.EXTRATO_FINANCEIRO);
        Protocolo__c prototocolo = (Protocolo__c) protocoloRepository.cadastrar(protocoloFactory.criarProtocolo(
            usr.Contact.AccountId, 
            usr.ContactId,
            ProtocoloPicklistsValues.PORTAL_DO_CLIENTE
        ));
        Case caso = caseFactory.criarCasoPortalFinanceiro(
            usr.Contact.AccountId, 
            usr.ContactId, 
            prototocolo.Id, 
            assunto.Id, 
            CasePickListsValues.TEMA_FINANCEIRO, 
            CasoTipoDeRegistro.FINANCEIRO
        );
        caseRepository.cadastrar(caso);
    }
}