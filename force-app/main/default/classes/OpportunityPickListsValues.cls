/**
 * @Author: Bruno Pereira
 * @Descrição: Valores das picklists do objeto Oportunidade
 * @Data: 04/10/2021
 */

public class OpportunityPickListsValues {
    //StageName
    public static final String FECHADOGANHO = 'Fechado Ganho';
    public static final String FECHADOPERDIDO = 'Fechado Perdido';
    public static final String ANALISE_CREDITO = 'Análise de Crédito';
    public static final String NEGOCIACAO = 'Negociação';
    public static final String AGUARDANDO_ACEITE = 'Aguardando Aceite';
    public static final String VALIDACAO_DADOS_BANCARIOS = 'Validação de Dados Bancários';
    public static final String PENDENTE = 'Pendente';
    public static final String COTACAO_CRIADA = 'Cotação Criada';
    public static final String OPORTUNIDADE_NOVA = 'Oportunidade Nova';
    public static final String EM_RENOVACAO = 'Em Renovação';
    public static final String PRE_ANALISE_CREDITO = 'Pré-análise de Crédito';
    //StageName
    
    //Forma Pagamento//
    public static final String DEBITO_CONTA = 'Débito em Conta';
    public static final String CARTAO_CREDITO = 'Cartão de Crédito';
    public static final String BOLETO = 'Boleto';
    public static final String PIX = 'PIX';
    public static final String BB_REALIZA = 'BB Realiza';
    //Forma Pagamento//

    //Origem//
    public static final String SITE = 'Site';
    public static final String RD_STATION = 'RD Station';
    public static final String CENTRAL_ATENDIMENTO_RECEPTIVO = 'Central_de_Atendimento_Receptivo';
    public static final String COMUNIDADE = 'Comunidade';
    public static final String ABANDONO_DE_CARRINHO = 'Abandono de Carrinho';
    //Origem//

    //Tipo da Oportunidade//
    public static final String ADESAO = 'Adesão';
    public static final String UPSELL = 'Upsell';
    public static final String REATIVACAO = 'Reativação';
    public static final String RENOVACAO = 'Renovação';
    public static final String UPGRADE_PLANO = 'Upgrade de Plano';
    public static final String ADESAO_DIARIAS = 'Adição de Diárias';
    public static final String ANTECIPACAO_RENOVACAO = 'Antecipação de renovação';
    public static final String FUTURA = 'Futura';
    //Tipo da Oportunidade//
    
    //Tipo de Pendência//
    public static final String ANALISE_DE_CREDITO = 'Análise de Crédito';
    public static final String FALHA_VINDI = 'Falha na Vindi';
    //Tipo de Pendência//

    //Motivo da Pendência//
    public static final String METODO_DE_PAGAMENTO = 'Método de pagamento';
    public static final String BIOMETRIA_NAO_APROVADA = 'Biometria não aprovada';
    //Motivo da Pendência//

    //Parecer do Analista//
    public static final String APROVADO = 'Aprovado';
    public static final String COM_PENDENCIAS = 'Com Pendências';
    //Parecer do Analista//

    //Assinatura_Para_Renovacao_Escolhida__c
    public static final String ASSINATURA_RENOVACAO_ESCOLHIDA_ATUAL = 'Assinatura Atual';
    public static final String ASSINATURA_RENOVACAO_ESCOLHIDA_UPGRADE_DOWNGRADE = 'Assinatura Upgrade/Downgrade';
    //Assinatura_Para_Renovacao_Escolhida__c

    //Motivo do Insucesso
    public static final String CANCELAMENTO_CONTRATO_FILHO = 'Cancelamento do contrato filho';
    public static final String FALHA_PROCESSO_UPGRADE = 'Falha no processo de upgrade do plano';
    public static final String NAO_PAGAMENTO_PRIMEIRA_PARCELA = 'Não pagamento da primeira parcela';
    public static final String CPF_COM_VALORES_EM_ABERTO = 'CPF com valores em aberto junto a Montreal';
    public static final String RECUSADO_PELA_ANALISE_CREDITO = 'Recusado pela análise de crédito';
    //Motivo do Insucesso

    //Recorrencia
    public static final String ANUAL_CARTAO_CREDITO = 'Anual - Cartão de crédito';
    public static final String ANUAL_PIX = 'Anual - PIX';
    public static final String ANUAL_BB_REALIZA = 'Anual - BB Realiza';
    public static final String MENSAL = 'Mensal';
    //Recorrencia

    //Status da Biometria Facial
    public static final String ENVIADA = 'Enviada';
    public static final String CONCLUIDA = 'Concluída';
    public static final String FALHA_NO_ENVIO = 'Falha no Envio';
    //Status da Biometria Facial

    //Score Biométrico
    public static final String RESULTADO_PENDENTE = 'Pendente';
    public static final String FALHA_AO_CONSULTAR = 'Falha ao Consultar';
    public static final String FALHA_NA_BIOMETRIA = 'Falha na Biometria';
    public static final String BAIXA_PROBABILIDADE = 'Baixa probabilidade';
    public static final String MEDIA_PROBABILIDADE = 'Média probabilidade';
    public static final String ALTA_PROBABILIDADE = 'Alta probabilidade';
    //Score Biométrico

    //Carencia
    public static final String UMA_PARCELA = '1 parcela';
    public static final String TRES_PARCELAS = '3 parcelas';
    public static final String SEIS_PARCELAS = '6 parcelas';
    //Carencia
}