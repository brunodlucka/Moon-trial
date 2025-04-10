public class CasoTipoDeRegistro {
    public static final Id GERAL;
    public static final Id RETENCAO;
    public static final Id CANCELAMENTO_ASSINATURA;
    public static final Id COBRANCA;
    public static final Id MANUTENCAO_ASSINATURA;
    public static final Id RESERVA;
    public static final Id REDUCAO;
    public static final Id FINANCEIRO;

     static {
        Map<String, Schema.RecordTypeInfo> tipoDeRegistroPorNome = Schema.SObjectType.Case
            .getRecordTypeInfosByDeveloperName();

        GERAL = tipoDeRegistroPorNome.get('Geral').getRecordTypeId();
        RETENCAO = tipoDeRegistroPorNome.get('Retencao').getRecordTypeId();
        CANCELAMENTO_ASSINATURA = tipoDeRegistroPorNome.get('Cancelamento_de_Assinaturas').getRecordTypeId();
        COBRANCA = tipoDeRegistroPorNome.get('Cobranca').getRecordTypeId();
        MANUTENCAO_ASSINATURA = tipoDeRegistroPorNome.get('Manutencao_de_Assinatura').getRecordTypeId();
        RESERVA = tipoDeRegistroPorNome.get('Reservas').getRecordTypeId();
        REDUCAO = tipoDeRegistroPorNome.get('Reducao').getRecordTypeId();
        FINANCEIRO = tipoDeRegistroPorNome.get('Financeiro').getRecordTypeId();
    } 
}