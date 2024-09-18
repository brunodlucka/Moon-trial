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

    @AuraEnabled
    public static String gerarExtrato(String recordId, Date dataInicio, Date dataFim) {

        System.debug('GERAR EXTRATO recordId --> ' + recordId);

        Contrato_Pai__c contratoPai = obterContratoPaiQueIniciouController(recordId);

        System.debug('contratoPai --> ' + contratoPai);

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

            System.debug('pageRef --> ' + pageRef);
            System.debug('pageRef.getContent() --> ' + pageRef.getContent());

            Blob pagina = !Test.isRunningTest() ? pageRef.getContent() : Blob.valueOf('Fake');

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
            return emailExtratoFinanceiro.enviar();
        } catch (Exception ex) {
            Log log = new Log();
            log.excecaoSemSalvar(ex);
            log.setContaId(contratoPai?.Conta__c);
            log.salvar();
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
}