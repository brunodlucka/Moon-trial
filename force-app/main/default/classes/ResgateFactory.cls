/**
 * @Author: Bruno
 * @Descrição: Classe utilizada para criacao de Resgate
 * @Data: 10/05/2022
 */

public class ResgateFactory {
    public Resgate__c criarResgate (Carta_de_Credito__c cartaCredito) {
        Resgate__c resgate = new Resgate__c();
        resgate.Conta__c = (String)cartaCredito.Conta__c;
        resgate.Caso__c = (String)cartaCredito.Caso__c;
        resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
        resgate.recordTypeId = ConfiguracaoEmpresaUtils.DESC_MENSALIDADE_RESGATE_RT;

        return resgate;
    }

    public Resgate__c criarResgate (CriarResgateInput entrada) {
        Resgate__c resgate = new Resgate__c();

        resgate.Caso__c = entrada.obterIdDoCaso();
        resgate.Conta__c = entrada.obterIdDaConta();
        resgate.Numero_da_reserva__c = entrada.obterNumeroDaReserva();
        resgate.Status__c = entrada.obterStatus();
        resgate.Id_Omnibees__c = entrada.obterUniqueID();
        resgate.RecordTypeId = entrada.obterIdDoTipoDeRegistro();

        return resgate;
    }

    public Item_de_resgate__c criarItemDeResgate (CriarItemDeResgateInput entrada) {
        Item_de_resgate__c itemDeResgate = new Item_de_resgate__c();

        itemDeResgate.Resgate__c = entrada.obterIdDoResgate();
        itemDeResgate.Check_in__c = entrada.obterDataDeCheckIn();
        itemDeResgate.Check_out__c = entrada.obterDataDeCheckOut();
        itemDeResgate.Administracao_Hotelaria__c = entrada.obterIdDaAdministracaoHotelaria();
        itemDeResgate.Item__c = entrada.obterItem();
        itemDeResgate.RecordTypeId = entrada.obterIdDoTipoDeRegistro();

        // TODO: remover isso
        itemDeResgate.CNPJ__c = '40367910000121';

        return itemDeResgate;
    }

    public class CriarResgateInput {
        private Id idDoTipoDeRegistro;
        private Id idDoCaso;
        private Id idDaConta;
        private String numeroDaReserva;
        private String status;
        private String uniqueID;

        public void definirUniqueID (String uniqueID) {
            this.uniqueID = uniqueID;
        }

        public void definirTipoDeRegistroComoResgate () {
            this.idDoTipoDeRegistro = ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT;
        }

        public void definirIdDoCaso (Id idDoCaso) {
            this.idDoCaso = idDoCaso;
        }

        public void definirIdDaConta (id idDaConta) {
            this.idDaConta = idDaConta;
        }

        public void definirStatusComoConfirmado () {
            this.status = ResgatePickListsValues.CONFIRMADO;
        }

        public void definirNumeroDaReserva (String numeroDaReserva) {
            this.numeroDaReserva = numeroDaReserva;
        }

        private String obterUniqueID() {
            return this.uniqueID;
        }

        private Id obterIdDoCaso () {
            return idDoCaso;
        }

        private Id obterIdDaConta () {
            return idDaConta;
        }

        private Id obterIdDoTipoDeRegistro () {
            return idDoTipoDeRegistro;
        }

        private String obterNumeroDaReserva () {
            return numeroDaReserva;
        }

        private String obterStatus () {
            return status;
        }
    }

    public class CriarItemDeResgateInput {
        private Id idDoTipoDeRegistro;
        private Id idDoResgate;
        private String item;
        private Date dataDeCheckIn;
        private Date dataDeCheckOut;
        private Id idDaAdministracaoHotelaria;

        public void definirTipoDeRegistroComoHotelReservaClubeMontreal () {
            this.idDoTipoDeRegistro = ConfiguracaoEmpresaUtils.HOTEL_RESERVA_CLUBE_MONTREAL_ITEM_DE_RESGATE_RT;
        }

        public void definirIdDoResgate (Id idDoResgate) {
            this.idDoResgate = idDoResgate;
        }

        public void definirItemComoHospedagem () {
            this.item = ItemDeResgatePickListsValues.ITEM_HOSPEDAGEM;
        } 

        public void definirDataDeCheckIn (Date dataDeCheckIn) {
            this.dataDeCheckIn = dataDeCheckIn;
        }

        public void definirDataDeCheckOut (Date dataDeCheckOut) {
            this.dataDeCheckOut = dataDeCheckOut;
        }
        
        public void definirIdDaAdministracaoHotelaria (Id idDaAdministracaoHotelaria) {
            this.idDaAdministracaoHotelaria = idDaAdministracaoHotelaria;
        }

        private Id obterIdDoResgate () {
            return idDoResgate;
        }

        private Date obterDataDeCheckIn () {
            return dataDeCheckIn;
        }

        private Date obterDataDeCheckOut () {
            return dataDeCheckOut;
        }

        private Id obterIdDoTipoDeRegistro () {
            return idDoTipoDeRegistro;
        }

        private Id obterIdDaAdministracaoHotelaria () {
            return idDaAdministracaoHotelaria;
        }

        private String obterItem () {
            return item;
        }
    }
}