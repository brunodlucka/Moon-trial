/**
 * @Author: Gabriel Oliveira
 * @Descrição: Web Service para obter registros do objeto Administração Hotelaria e tipo de registro "Hoteis" via Hub da Xnet.
 * @Data: 19/10/2022
 */

@RestResource(urlMapping='/v1/hoteis')
global class HoteisOmnibeesController {

    @HttpGet
    global static Resposta obterTodosOsHoteisAtivos() {
        Resposta resposta = new Resposta();

        List<Administracao_Hotelaria__c> admHotelariaHoteis = new AdministracaoHotelariaRepository().obterTodosOsHoteisAtivos();
        resposta.converterDa(admHotelariaHoteis);
        RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);

        return resposta;
    }

    @HttpPost
    global static Resposta obterHoteisPorCodigo(Requisicao requisicao) {
        Resposta resposta = new Resposta();

        try {
            if(naoInformouCodigoDaCidadeOuDoHotel(requisicao)) {
                resposta.definirQuantidadeTotal(0);
                RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.NOT_FOUND);
                return resposta;
            }

            AdministracaoHotelariaRepository admHotelariaRepo = new AdministracaoHotelariaRepository();

            List<Administracao_Hotelaria__c> admHotelariaHoteis;

            if(String.isBlank(requisicao.codigoHotel)) {
                admHotelariaHoteis = admHotelariaRepo.obterHoteisAtivosPeloCodigoDaCidade(requisicao.codigoCidade);
            }
            else {
                admHotelariaHoteis = admHotelariaRepo.obterHoteisAtivosPeloCodigoDoHotel(requisicao.codigoHotel);
            }

            resposta.converterDa(admHotelariaHoteis);
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.OK);

        } catch (Exception ex) {
            new Log().excecao(ex);
            RestUtil.definirCodigoDeStatusDaRespostaAtual(StatusCode.INTERNAL_SERVER_ERROR);
        }

        return resposta;
    }

    private static Boolean naoInformouCodigoDaCidadeOuDoHotel(Requisicao requisicao) {
        return String.isBlank(requisicao.codigoHotel) && String.isBlank(requisicao.codigoCidade);
    }

    global class Requisicao {
        public String codigoHotel;
        public String codigoCidade;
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
                hotel.amenidades = admHotelariaHotel.Amenidades__c?.stripHtmlTags();

                this.hoteis.add(hotel);
            }

            definirQuantidadeTotal(this.hoteis.size());
        }

        private void definirQuantidadeTotal(Integer quantidadeTotal) {
            this.quantidadeTotal = quantidadeTotal;
        }
    }

    @TestVisible
    private class HotelDTO {
        public String nome;
        public String codigo;
        public String amenidades;
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
