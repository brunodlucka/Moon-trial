public without sharing class ResgateMinhasReservasController {
	@AuraEnabled
    public static Retorno minhasReservas(String numeroDaReserva, String statusDaReserva, String dataInicio, String dataFim) {
        try {
            String contaId = obterIdDaContaLogada();
            ResgateMinhasReservasUseCase resgateMinhasReservasUseCase = obterUseCase();
            List<Resgate__c> resgates = resgateMinhasReservasUseCase.minhasReservas(numeroDaReserva, statusDaReserva, dataInicio, dataFim, contaId);
        	return new Retorno().preencherListaDeReservas(resgates);
        }catch(Exception ex) {
            new Log().excecao(ex);
            return new Retorno().ocorreuErro();
        }
    }
    
    // Verificar classe correta para inserção do metodo
    @AuraEnabled(cacheable=true)
    public static String obtemIdRecordType() {
        return  ResgateTipoDeRegistro.RESERVA;
    }
    
    private static Id obterIdDaContaLogada() {
    	return new UserRepository().obterUsuarioLogado().AccountId;
    }
    
    
    private static ResgateMinhasReservasUseCase obterUseCase() {
        ResgateMinhasReservasUseCase useCase = new ResgateMinhasReservasUseCase();
        return useCase;
    }
    
    public class Retorno {
        @AuraEnabled public String Status {get; set;}
        @AuraEnabled public List<Reserva> minhasReservas {get; set;}

        public Retorno() {
            this.minhasReservas = new List<Reserva>();
        }

        public Retorno preencherListaDeReservas(List<Resgate__c> resgates) {
            for(Resgate__c resgate : resgates) {
                this.minhasReservas.add(new Reserva(resgate));
            }
            return this;
        }

        public Retorno ocorreuErro() {
            this.Status = 'ERRO';
            this.minhasReservas = new List<Reserva>();
            return this;
        }
    }

    public class Reserva {
        @AuraEnabled public String Hotel {get; set;}
        @AuraEnabled public String Cidade {get; set;}
        @AuraEnabled public String Estado {get; set;}
        @AuraEnabled public Datetime Checkin {get; set;}
        @AuraEnabled public Datetime Checkout {get; set;}
        @AuraEnabled public String Status {get; set;}
        @AuraEnabled public String NumeroReserva {get; set;}
        @AuraEnabled public String StatusClass {get; set;}

        public Reserva(Resgate__c resgate) {

            String cidadeNoPrimeiroRelacionamento = resgate.Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c;
            String estadoNoPrimeiroRelacionamento = resgate.Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c;
            String cidadeNoSegundoRelacionamento  = resgate.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Cidade_Omnibees__c;
            String estadoNoSegundoRelacionamento  = resgate.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Estado_Omnibees__c;

            this.Hotel = resgate.Hotel__c;
            this.Cidade = cidadeNoPrimeiroRelacionamento != null ? cidadeNoPrimeiroRelacionamento : cidadeNoSegundoRelacionamento;
            this.Estado = estadoNoPrimeiroRelacionamento != null ? estadoNoPrimeiroRelacionamento : estadoNoSegundoRelacionamento;
            this.Checkin = resgate.Check_in__c;
            this.Checkout = resgate.Check_out__c;
            this.NumeroReserva = resgate.Numero_da_reserva__c;
            this.Status = resgate.Status__c;

            if(resgate.Status__c == ResgatePickListsValues.CANCELADO){
                this.StatusClass = 'canceladoStatusClass slds-box slds-grid slds-grid_align-center';
            }else if(resgate.Status__c == ResgatePickListsValues.UTILIZADO) {
                this.StatusClass = 'utilizadoStatusClass slds-box slds-grid slds-grid_align-center';
            }else if(resgate.Status__c == ResgatePickListsValues.CONFIRMADO) {
                this.StatusClass = 'confirmadoStatusClass slds-box slds-grid slds-grid_align-center';
            }
        }
    }

}