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

        // Novos campos
<<<<<<< HEAD
        if(entrada.obterCpf().length() == 14){
            hospede.CNPJ__c = entrada.obterCpf();
        }else{
            hospede.CPF__c = entrada.obterCpf();
        }
=======
        hospede.CPF__c = entrada.obterCpf();
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        hospede.Telefone_Contato__c = entrada.obterTelefone();
        hospede.Data_de_Nascimento__c = entrada.obterDataNascimento();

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

        // Novos campos
        private String cpf;
        private String telefone;
        private Date dataNascimento;

        public void definirIdDoResgate(Id idDoResgate){
            this.idDoResgate = idDoResgate;
        }

        public void definirTipoComoAdulto(){
            this.tipo = 'Adulto';
        }

        public void definirTipoComoCrianca(){
            this.tipo = 'Criança';
        }
        
        public void definirTipoRegistroReserva() {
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

        // Métodos dos novos campos
        public void definirCpf(String cpf){
            this.cpf = cpf;
        }

        public void definirTelefone(String telefone){
            this.telefone = telefone;
        }

        public void definirDataNascimento(Date dataNascimento){
            this.dataNascimento = dataNascimento;
        }

        private String obterCpf(){
            return cpf;
        }

        private String obterTelefone(){
            return telefone;
        }

        private Date obterDataNascimento(){
            return dataNascimento;
        }
    }
}
