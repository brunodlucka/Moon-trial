public without sharing class CarrinhoDeReservaDadosUseCase {

    @AuraEnabled(cacheable=true)
    public static Resultado obterDadosDeConsulta(String token){

        CarrinhoDeReservaRepository carrinhoRepo = new CarrinhoDeReservaRepository();
        AdministracaoHotelariaRepository admHotelariaRepo = new AdministracaoHotelariaRepository();
        List<CarrinhoReserva__c> carrinho = carrinhoRepo.obterPorToken(token);

        if(carrinho.size() > 0){

            DadosConsulta dados = (DadosConsulta) System.JSON.deserialize(carrinho[0].DadosConsulta__c, DadosConsulta.class);

            List<Administracao_Hotelaria__c> dadosDestino = admHotelariaRepo.obterDadosDeDestinoPeloCodigoDoHotel(String.valueOf(dados.codigoHotel));

            if(dadosDestino.size() < 0) return null;

            Resultado resultado = new Resultado();
            resultado.checkIn = dados.checkIn;
            resultado.checkOut = dados.checkOut;
            resultado.codigoHotel = dados.codigoHotel;

            List<Quarto> quartoLista = new List<Quarto>();

            for (Quartos quartoFor : dados.quartos) {

                Quarto quarto = new Quarto();
                quarto.adultos = quartoFor.quantidadeAdultos;
                List<Criancas> criancasLista = new List<Criancas>();

                for(Integer i = 0; i < quartoFor.menores.size(); i++){
                    Criancas crianca = new Criancas();
                    crianca.idade = String.ValueOf(quartoFor.menores[i]);
                    crianca.numero = i;
                    criancasLista.add(crianca);
                }

                quarto.criancas = criancasLista;
                quartoLista.add(quarto);
            }

            Destino destino = new Destino();
            String tipoLocalizacao = dadosDestino[0].Localizacao__r.RecordType.DeveloperName;

            switch on tipoLocalizacao.toUpperCase() {
                when 'BAIRROS' {
                    destino.cidadeId = dadosDestino[0].Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c;
                    destino.estadoId = dadosDestino[0].Localizacao__r.Localizacao__r.Id_do_estado_Omnibees__c;
                    destino.paisId   = dadosDestino[0].Localizacao__r.Localizacao__r.Id_do_pais_Omnibees__c;
                }
                when 'CIDADES' {
                    destino.cidadeId = dadosDestino[0].Localizacao__r.Id_da_cidade_Omnibees__c;
                    destino.estadoId = dadosDestino[0].Localizacao__r.Id_do_estado_Omnibees__c;
                    destino.paisId   = dadosDestino[0].Localizacao__r.Id_do_pais_Omnibees__c;
                }
            }

            destino.hotelId = String.ValueOf(dados.codigoHotel);
            destino.nome = dadosDestino[0].Hotel_Omnibees__c;
            destino.tipoRegistro = 'Hoteis';
            
            resultado.quartos = quartoLista;
            resultado.destino = destino;
            return resultado;
        }else {
            return null;
        }

    }

    public class Resultado{
        @AuraEnabled
        public String checkIn { get; set; }
        @AuraEnabled
        public String checkOut { get; set; }
        @AuraEnabled
        public List<Quarto> quartos { get; set; }
        @AuraEnabled
        public Integer codigoHotel { get; set; }
        @AuraEnabled
        public Destino destino { get; set; }
    }
    public class Destino{
        @AuraEnabled
        public String cidadeId { get; set; }
        @AuraEnabled
        public String estadoId { get; set; }
        @AuraEnabled
        public String paisId { get; set; }
        @AuraEnabled
        public String hotelId { get; set; }
        @AuraEnabled
        public String tipoRegistro { get; set; }
        @AuraEnabled
        public String nome { get; set; }
    }
    public class Quarto{
        @AuraEnabled
        public Integer adultos { get; set; }
        @AuraEnabled
        public List<Criancas> criancas { get; set; }
    }
    public class Criancas{
        @AuraEnabled
        public String idade { get; set; }
        @AuraEnabled
        public Integer numero { get; set; }
    }
    
    public class DadosConsulta{
        @AuraEnabled
        public String checkIn { get; set; }
        @AuraEnabled
        public String checkOut { get; set; }
        @AuraEnabled
        public List<Quartos> quartos { get; set; }
        @AuraEnabled
        public Integer codigoHotel { get; set; }
    }
    public class Quartos{
        @AuraEnabled
        public Integer quantidadeAdultos { get; set; }
        @AuraEnabled
        public Integer codigoQuarto { get; set; }
        @AuraEnabled
        public List<Integer> menores { get; set; }
    }
}