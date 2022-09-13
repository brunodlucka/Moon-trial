public class HospedeFactory 
{
    public Hospede__c criarHospede(CriarHospedeInput entrada) 
    {
        Hospede__c hospede = new Hospede__c();

        hospede.Name = entrada.obterNomeDoHospede();
        hospede.Tipo__c = entrada.obterTipo();
        hospede.Idade__c = entrada.obterIdade();
        hospede.Quarto__c = entrada.obterQuarto();
        hospede.Resgate__c = entrada.obterIdDoResgate();
        hospede.Item_de_resgate__c = entrada.obterIdQuartoItemResgate();
		hospede.RecordTypeId = entrada.obterIdDoTipoDeRegistro();
        return hospede;
    }

    public class CriarHospedeInput 
    {
        private Id idDoResgate;
        private String tipo;
        private Integer idade;
        private String nomeDoHospede;
        private Integer quarto;
        private Id idQuartoItemResgate;
        private Id idTipoRegistro;
        private Id RecordTypeId;

        public void definirIdDoResgate(Id idDoResgate){
            this.idDoResgate = idDoResgate;
        }

        public void definirTipoComoAdulto(){
            this.tipo = 'Adulto';
        }

        public void definirTipoComoCrianca(){
            this.tipo = 'Criança';
        }
        
        public void definirTipoRegistroReserva () {
            this.RecordTypeId = HospedeTipoDeRegistro.RESERVA;
        }

        public Id ObterIdTipoDeRegistroRegistro() {
            return this.RecordTypeId;
        }       
        
        public void definirIdade(Integer idade){
            this.idade = idade;
        }

        public void definirQuarto(Integer quarto){
            this.quarto = quarto;
        }
        
        public void definirNomeDoHospede(String nomeDoHospede){
            this.nomeDoHospede = nomeDoHospede;
        }
        
        private Id obterIdDoTipoDeRegistro () {
            return RecordTypeId;
        }

        private String obterTipo(){
            return tipo;
        }

        private Integer obterIdade(){
            return idade;
        }

        private Id obterIdDoResgate(){
            return idDoResgate;
        }

        private String obterNomeDoHospede(){
            return nomeDoHospede;
        }

        private Integer obterQuarto(){
            return quarto;
        }

        public void definirIdQuartoItemResgate(Id idQuartoItemResgate){
            this.idQuartoItemResgate = idQuartoItemResgate;
        }
        
        private Id obterIdQuartoItemResgate(){
            return idQuartoItemResgate;
        }
    }
}