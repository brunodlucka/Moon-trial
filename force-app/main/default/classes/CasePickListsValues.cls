/**
 * @Author: Gabriel Oliveira
 * @Descrição: Valores das picklists do objeto Case
 * @Data: 10/11/2021
 */

public class CasePickListsValues {

    // Tipo_de_atendimento__c
    public static final String ATIVO = 'Ativo';
    public static final String RECEPTIVO = 'Receptivo';
    // Tipo_de_atendimento__c

    // Nivel_de_atendimento__c
    public static final String PRIMEIRO_NIVEL = '1º Nível';
    public static final String SEGUNDO_NIVEL = '2º Nível';
    // Nivel_de_atendimento__c

    // Categoria__c
    public static final String AUTOMATICO = 'Automático';
    public static final String SOLICITACAO = 'Solicitação';
    public static final String FIDELIZA = 'Fideliza';
    // Categoria__c

    // Status
    public static final String NOVO = 'Novo';
    public static final String FINALIZADO = 'Finalizado';
    public static final String EM_ANDAMENTO = 'Em andamento';
    public static final String AGUARDANDO_APROVACAO = 'Aguardando aprovação';
    // Status

    // Origem__c
    public static final String AUTOMACAO = 'Automação';
    public static final String URA = 'URA';
    public static final String WEB = 'Web';
    public static final String PORTAL_CLIENTE = 'Portal do Cliente';
    // Origem__c

    // Segmentacao_URA__c
    public static final String SAC = 'SAC';
    // Segmentacao_URA__c

    // Tipo_de_cancelamento__c
    public static final String CANCELAMENTO_CREDITO = 'Cancelamento voluntário crédito';
    public static final String CANCELAMENTO_DEBITO = 'Cancelamento voluntário débito';
    public static final String CANCELAMENTO_QUITADO = 'Cancelamento voluntário quitado';
    // Tipo_de_cancelamento__c
    
    //Priority
    public static final String PRIORIDADE_ALTA = 'Alta';
    public static final String PRIORIDADE_MEDIA = 'Média';
    public static final String PRIORIDADE_BAIXA = 'Baixa';
    //Priority

    //Motivo_do_cancelamento__c
    public static final String CLIENTE_INADIMPLENTE_EM_4_PARCELAS = 'Cliente inadimplente em 4 parcelas';
    public static final String DESISTENCIA_DENTRO_7_DIAS = 'Desistência dentro 7 dias';
    //Motivo_do_cancelamento__c

    //Motivo_da_finalizacao__c
    public static final String MOTIVO_FINALIZACAO_FATURA_CANCELADA = 'Fatura cancelada';
    public static final String MOTIVO_FINALIZACAO_INATIVIDADE = 'Inatividade';
    public static final String MOTIVO_FINALIZACAO_CANCELAMENTO_INVOLUNTARIO = 'Cancelamento involuntário';
    //Motivo_da_finalizacao__c

    //Cancelamento_Parcial_ou_Total__c
    public static final String PARCIAL = 'Parcial';
    public static final String TOTAL = 'Total';
    //Cancelamento_Parcial_ou_Total__c

    //MotivoPerdaoNoShow__c
    public static final String AUTORIZADO_HOTEL = 'Autorizado pelo hotel';
    public static final String AUTORIZADO_GESTOR = 'Autorizado pelo gestor';
    //MotivoPerdaoNoShow__c

    // Assunto__r.Name
    public static final String ASSUNTO_COBRANCA_MANUAL = 'Cobrança manual';
    public static final String ASSUNTO_ADICAO_DIARIAS = 'Adição de diárias';
    public static final String ASSUNTO_MARCACAO_DE_RESERVA = 'Marcação de reserva';
    // Assunto__r.Name

    // Forma_de_pagamento__c
    public static final String FORMA_PAGTO_BOLETO = 'Boleto';
    public static final String FORMA_PAGTO_CARTAO_DE_CREDITO = 'Cartão de crédito';
    public static final String FORMA_PAGTO_DEBITO_EM_CONTA = 'Débito em conta';
    // Forma_de_pagamento__c
    
    // MotivoDaBonificacao__c
    public static final String BONIFICADAS_PROMOCAO = 'Diárias bonificadas Promoção';
    public static final String BONIFICADAS_RETENCAO = 'Diárias bonificadas retenção';
    public static final String BONIFICADAS_INDICACAO = 'Diárias indicação amigos';
    // MotivoDaBonificacao__c

    // Tema__c
    public static final String TEMA_AGENCIA = 'Agência';
    public static final String TEMA_ATENDIMENTO = 'Atendimento';
    public static final String TEMA_CADASTRO = 'Cadastro';
    public static final String TEMA_FINANCEIRO = 'Financeiro';
    public static final String TEMA_OUVIDORIA = 'Ouvidoria';
    public static final String TEMA_PLANO = 'Plano';
    public static final String TEMA_RESERVA = 'Reserva';
    public static final String TEMA_RETAGUARDA = 'Retaguarda';
    public static final String TEMA_RETENCAO = 'Retenção';
    public static final String TEMA_SISTEMA = 'Sistema';
    // Tema__c

}