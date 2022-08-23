public class HospedeFactory {
    public Hospede__c criarHospede (CriarHospedeInput entrada) {
        Hospede__c hospede = new Hospede__c();
		//entrada.definirTipoRegistroReserva();
        
        hospede.Name = entrada.obterNomeDoHospede();
        hospede.Tipo__c = entrada.obterTipo();
        hospede.Idade__c = entrada.obterIdade();
        hospede.Quarto__c = entrada.obterQuarto();
        hospede.Resgate__c = entrada.obterIdDoResgate();
        hospede.RecordTypeId = entrada.obterIdDoTipoDeRegistro();
        system.debug('HospedeFactory-RecordTypeId: '+ hospede.RecordTypeId);
        return hospede;
    }

    public class CriarHospedeInput {
        private Id idDoResgate;
        private String tipo;
        private Integer idade;
        private String nomeDoHospede;
        private Integer quarto;
        private Id RecordTypeId;        

        public CriarHospedeInput(){
          // define como padrão de RecordType como 'Conversao'
          definirTipoRegistroConversao();  
        } 
        
        public void definirIdDoResgate (Id idDoResgate) {
            this.idDoResgate = idDoResgate;
        }

        public void definirTipoComoAdulto () {
            this.tipo = 'Adulto';
        }

        public void definirTipoComoCrianca () {
            this.tipo = 'Criança';
        }

        public void definirIdade (Integer idade) {
            this.idade = idade;
        }

        public void definirQuarto (Integer quarto) {
            this.quarto = quarto;
        }
        
        public void definirNomeDoHospede (String nomeDoHospede) {
            this.nomeDoHospede = nomeDoHospede;
        }
        
        public void definirTipoRegistroReserva () {
            this.RecordTypeId = HospedeTipoDeRegistro.RESERVA;
        }

        public void definirTipoRegistroConversao () {
            this.RecordTypeId = HospedeTipoDeRegistro.CONVERSAO;
        }
        
        public Id ObterIdTipoDeRegistroRegistro() {
            return this.RecordTypeId;
        }       
        
        private String obterTipo () {
            return tipo;
        }

        private Integer obterIdade () {
            return idade;
        }

        private Id obterIdDoResgate () {
            return idDoResgate;
        }

        private String obterNomeDoHospede () {
            return nomeDoHospede;
        }

        private Integer obterQuarto () {
            return quarto;
        }
        
        private Id obterIdDoTipoDeRegistro () {
            return RecordTypeId;
        }
    }
}