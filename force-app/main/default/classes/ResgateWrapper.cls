public without sharing class ResgateWrapper {
    private Resgate__c resgate;

    public ResgateWrapper(Resgate__c resgate) {
        this.resgate = resgate;
    }

    public Id obterIdDoResgate() {
        return this.resgate.Id;
    }

    public Boolean obterLegado() {
        return this.resgate.Legado__c;
    }

    public String obterNumeroDaReserva() {
        return this.resgate.Numero_da_reserva__c;
    }

    public String obterNomeDoHotel() {
        return
        String.isNotBlank(this.resgate.Administracao_Hotelaria__r.Nome_padrao__c)
        ?
        this.resgate.Administracao_Hotelaria__r.Nome_padrao__c 
        :
        this.resgate.Administracao_Hotelaria__r.Hotel_Omnibees__c;
    }

    public String obterEnderecoDoHotel() {
        return this.resgate.Administracao_Hotelaria__r.Endereco_do_hotel_Omnibees__c;
    }

    public String obterCidadeDoHotel() {
        return
        String.isNotBlank(this.resgate.Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c)
        ?
        this.resgate.Administracao_Hotelaria__r.Localizacao__r.Nome_padrao__c
        :
        this.resgate.Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c;
    }

    public String obterEstadoDoHotel() {
        return this.resgate.Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c;
    }

    public String obterDataDeCheckIn() {
        return this.resgate.Check_in__c.date().format();
    }

    public String obterDataDeCheckOut() {
        return this.resgate.Check_out__c.date().format();
    }

    public String obterHoraDeCheckIn() {
        return this.resgate.Check_in__c.format().substringAfter(' ');
    }

    public String obterHoraDeCheckOut() {
        return this.resgate.Check_out__c.format().substringAfter(' ');
    }

    public Datetime obterDataHoraDeCheckIn() {
        return this.resgate.Check_in__c;
    }

    public Datetime obterDataHoraDeCheckOut() {
        return this.resgate.Check_out__c;
    }

    public Integer obterCodigoDoHotel() {
        return integer.valueof(this.resgate.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c);
    }

    public Date obterDataDeCancelamentoGratis() {
        return this.resgate.Data_Cancelamento_Gratis__c;
    }

    public String obterStatusDaReserva() {
        return this.resgate.Status__c;
    }

    public Id obterIdDaConta() {
        return this.resgate.Conta__c;
    }

    public String obterNomeDaConta() {
        return this.resgate.Conta__r.Name;
    }

    public String obterPrimeiroNomeDaConta() {
        return obterNomeDaConta().substringBefore(' ');
    }

    public String obterEmailDaConta() {
        return this.resgate.Conta__r.Email__c;
    }

    /*****************************************/
    /* US 2392220 - Daniel Fehnle 28/09/2022 */
    /*****************************************/

    public Boolean verificarDataAtualDataCancelamento() {
        return (this.resgate.Data_Cancelamento_Gratis__c < Date.today());
    }

    /*********************************************/
    /* Fim US 2392220 - Daniel Fehnle 28/09/2022 */
    /*********************************************/

    public String obterStatusDaReservaParaEnvioDeEmail() {
        String status = obterStatusDaReserva();
        Map<String, String> statusMap = obterMapaDeStatus();

        if(statusMap.containsKey(status)) {
            return statusMap.get(status);
        }

        return status;
    }

    public String obterStatusDaReservaParaVoucher() { 
        String status = obterStatusDaReserva();
        Map<String, String> statusMap = obterMapaDeStatus();
        if(statusMap.containsKey(status)) {
            return getStatusComPrimeiraLetraMaiuscula(statusMap.get(status));
        }

        return getStatusComPrimeiraLetraMaiuscula(status);
    }

    public String getStatusComPrimeiraLetraMaiuscula(String status) { 
        if (String.isNotBlank(status)) {
            status = status.substring(0, 1).toUpperCase() + status.substring(1).toLowerCase();
        }
        return status;
    }

    private Map<String, String> obterMapaDeStatus() {
        return new Map<String, String> {
            'Cancelado' => 'cancelada',
            'Confirmado' => 'confirmada',
            'Utilizado' => 'utilizada'
        };
    }
}