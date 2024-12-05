@isTest
public class LogTipoTest {

    @isTest
    public static void testarTiposDeLog() {
        System.assertEquals('Exceção', LogTipo.EXCECAO);
        System.assertEquals('Integração Vindi', LogTipo.INTEGRACAO_VINDI);
        System.assertEquals('Integração Omnibees', LogTipo.INTEGRACAO_OMNIBEES);
        System.assertEquals('Integração Site Montreal', LogTipo.INTEGRACAO_SITE_MONTREAL);
        System.assertEquals('Integração Login SAP', LogTipo.INTEGRACAO_LOGIN_SAP);
        System.assertEquals('Integração SAP', LogTipo.INTEGRACAO_SAP);
        System.assertEquals('Integração Parcela SAP', LogTipo.INTEGRACAO_PARCELA_SAP);
        System.assertEquals('Integração Cliente Adimplente SAP', LogTipo.INTEGRACAO_ADIMPLENCIA_SAP);
        System.assertEquals('Integração Parceiro Externo', LogTipo.INTEGRACAO_PARCEIRO_EXTERNO);
        System.assertEquals('Integração Cliente Adimplente Vindi', LogTipo.INTEGRACAO_ADIMPLENCIA_VINDI);
        System.assertEquals('Integração Atualização Oportunidade', LogTipo.INTEGRACAO_ATUALIZACAO_OPORTUNIDADE);
        System.assertEquals('WebHook Fatura Emitida', LogTipo.WEBHOOK_FATURA_EMITIDA);
        System.assertEquals('WebHook Fatura Paga', LogTipo.WEBHOOK_FATURA_PAGA);
        System.assertEquals('WebHook Cobrança Rejeitada', LogTipo.WEBHOOK_COBRANCA_REJEITADA);
        System.assertEquals('WebHook Cobrança Cancelada', LogTipo.WEBHOOK_COBRANCA_CANCELADA);
        System.assertEquals('Obter Token Autenticação', LogTipo.OBTER_TOKEN_AUTENTICACAO);
        System.assertEquals('Consulta Serasa', LogTipo.CONSULTA_SERASA);
        System.assertEquals('Tarefas Agendadas', LogTipo.TAREFAS_AGENDADAS);
        System.assertEquals('Erro ao Enviar E-mail', LogTipo.ERRO_AO_ENVIAR_EMAIL);
        System.assertEquals('Adição diária comunidade', LogTipo.ADICAO_DIARIA_COMUNIDADE);
        System.assertEquals('Upgrade plano comunidade', LogTipo.UPGRADE_PLANO_COMUNIDADE);
        System.assertEquals('Pontuação da reserva Omnibees', LogTipo.PONTUACAO_RESERVA_OMNIBEES);
        System.assertEquals('Agente Omni-Channel', LogTipo.AGENTE_OMNI_CHANNEL);
        System.assertEquals('Ganhar Oportunidade', LogTipo.GANHAR_OPORTUNIDADE);
    }
}