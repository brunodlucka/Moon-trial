/**
 * @Author: Gabriel Oliveira
 * @Descrição: Web Service para obter registros do objeto Administração Hotelaria e tipo de registro "Hoteis" via Hub da Xnet.
 * @Data: 19/10/2022
 */

@RestResource(urlMapping='/v1/hoteis/*')
global class HoteisOmnibeesController {

    @HttpGet
    global static Resposta obterHoteis() {
        Resposta resposta = new Resposta();

        try {
            RestRequest request = RestContext.request;
            String codigoDaCidadeOuHotel = request.requestURI.substring(request.requestURI.lastIndexOf('/')+1);

            AdministracaoHotelariaRepository admHotelariaRepo = new AdministracaoHotelariaRepository();

            List<Administracao_Hotelaria__c> admHotelariaHoteis;

            if(String.isBlank(codigoDaCidadeOuHotel)) {
                admHotelariaHoteis = admHotelariaRepo.obterTodosOsHoteisAtivos();
                resposta.converterDa(admHotelariaHoteis);
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
                return resposta;
            }

            admHotelariaHoteis = admHotelariaRepo.obterHoteisAtivosPeloCodigoDaCidade(codigoDaCidadeOuHotel);

            if(admHotelariaHoteis.isEmpty()) {
                admHotelariaHoteis = admHotelariaRepo.obterHoteisAtivosPeloCodigoDoHotel(codigoDaCidadeOuHotel);
            }

            if(admHotelariaHoteis.isEmpty()) {
                resposta.definirQuantidadeTotal(0);
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
                return resposta;
            }

            resposta.converterDa(admHotelariaHoteis);
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);
        }
        catch (Exception ex) {
            new Log().excecao(ex);
        }

        return resposta;
    }

    global class Resposta {
        public Integer quantidadeTotal;
        public List<HotelDTO> hoteis;

        public Resposta() {
            this.hoteis = new List<HotelDTO>();
        }

        public void converterDa(List<Administracao_Hotelaria__c> admHotelariaHoteis) {
            for(Administracao_Hotelaria__c admHotelariaHotel : admHotelariaHoteis) {
                HotelDTO hotel = new HotelDTO();
                hotel.nome = admHotelariaHotel.Hotel_Omnibees__c;
                hotel.codigo = admHotelariaHotel.Id_do_hotel_Omnibees__c;
                hotel.amenidades = admHotelariaHotel.Amenidades__c;

                this.hoteis.add(hotel);
            }

            definirQuantidadeTotal(this.hoteis.size());
        }

        private void definirQuantidadeTotal(Integer quantidadeTotal) {
            this.quantidadeTotal = quantidadeTotal;
        }
    }

    private class HotelDTO {
        public String nome;
        public String codigo;
        public String amenidades;
    }
}
