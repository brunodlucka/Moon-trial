@isTest
public class ObterDescricaoHoteisOmnibeesUseCaseTest {

    @isTest
    public static void integrouComSucessoDeveMontarDetalhesDoHotelTest() {
        ObterDescricaoHoteisOmnibeesUseCase.DetalhesDoHotel detalhesDoHotel = new ObterDescricaoHoteisOmnibeesUseCase (
            new DescricaoDeHoteisOmnibeesCalloutStub(), new HorariosDeHoteisOmnibeesCallOutStub()).executar(new RequisicaoStub());

        System.assertEquals('https://imagem.com/Images/1/Property/12.jpg', detalhesDoHotel.obterUrlsDeImagensDoHotel()[0], 'Deveria retornar esta imagem');
        System.assertEquals('https://imagem.com/Images/1/Property/13.jpg', detalhesDoHotel.obterUrlsDeImagensDoHotel()[1], 'Deveria retornar esta imagem');
        System.assertEquals('https://imagem.com/Images/1/Property/14.jpg', detalhesDoHotel.obterUrlsDeImagensDoHotel()[2], 'Deveria retornar esta imagem');
        System.assertEquals('https://imagem.com/Images/1/Property/15.jpg', detalhesDoHotel.obterUrlsDeImagensDoHotel()[3], 'Deveria retornar esta imagem');
        System.assertEquals('https://imagem.com/Images/1/Property/16.jpg', detalhesDoHotel.obterUrlsDeImagensDoHotel()[4], 'Deveria retornar esta imagem');

        System.assertEquals('02:00 PM', detalhesDoHotel.obterHoraDeCheckIn(), 'A hora de checkin deveria ser 02:00 PM');
        System.assertEquals('12:00 PM', detalhesDoHotel.obterHoraDeCheckOut(), 'A hora de checkout deveria ser 12:00 PM');

        System.assertEquals('Este é um texto de descrição qualquer', detalhesDoHotel.obterDescricaoQuartos()[0].obterDescriptiveText(), 'Deveria retornar esta imagem');
        System.assertEquals(4, detalhesDoHotel.obterDescricaoQuartos()[0].obterMaxOccupancy(), 'A ocupação máxima deveria ser de 4 pessoas');
        System.assertEquals(1645, detalhesDoHotel.obterDescricaoQuartos()[0].obterIdQuarto(), 'O id do quarto deveria ser 1645');

        System.assertEquals('Ar Condicionado', detalhesDoHotel.obterDescricaoQuartos()[0].obterRoomAmenities()[0], 'A comodidade deveria ser esta');
        System.assertEquals('Telefone', detalhesDoHotel.obterDescricaoQuartos()[0].obterRoomAmenities()[1], 'A comodidade deveria ser esta');
        System.assertEquals('Área de Estar', detalhesDoHotel.obterDescricaoQuartos()[0].obterRoomAmenities()[2], 'A comodidade deveria ser esta');
        System.assertEquals('Frigobar', detalhesDoHotel.obterDescricaoQuartos()[0].obterRoomAmenities()[3], 'A comodidade deveria ser esta');

        System.assertEquals('Descrição 1', detalhesDoHotel.obterDescricaoQuartos()[0].obterDescription()[0], 'A descrição deveria ser esta');
        System.assertEquals('Descrição 2', detalhesDoHotel.obterDescricaoQuartos()[0].obterDescription()[1], 'A descrição deveria ser esta');
        System.assertEquals('Descrição 3', detalhesDoHotel.obterDescricaoQuartos()[0].obterDescription()[2], 'A descrição deveria ser esta');
        System.assertEquals('Descrição 4', detalhesDoHotel.obterDescricaoQuartos()[0].obterDescription()[3], 'A descrição deveria ser esta');
    }

    @isTest
    public static void erroNaIntegracaoDeDescricaoDeHoteisNaoDeveMontarDetalhesDoHotelTest() {
        try {
            new ObterDescricaoHoteisOmnibeesUseCase (
                new ErroAoObterDescricaoDeHoteisOmnibeesCalloutStub(), new HorariosDeHoteisOmnibeesCallOutStub()).executar(new RequisicaoStub());
        } 
        catch (Exception ex) {
            System.debug('excecao >>>> ' + ex);
            System.assert(ex.getMessage().contains('Ocorreu um erro ao obter informações do hotel'));
        }
    }

    @isTest
    public static void erroNaIntegracaoDeHorariosNaoDeveMontarDetalhesDoHotelTest() {
        try {
            new ObterDescricaoHoteisOmnibeesUseCase (
                new DescricaoDeHoteisOmnibeesCalloutStub(), new ErroAoObterHorariosDeHoteisOmnibeesCallOutStub()).executar(new RequisicaoStub());
        } 
        catch (Exception ex) {
            System.debug('excecao >>>> ' + ex);
            System.assert(ex.getMessage().contains('Ocorreu um erro ao buscar os horários de check-in e check-out'));
        }
    }


    // classes auxiliares
    public class RequisicaoStub implements ObterDescricaoHoteisOmnibeesUseCase.IRequisicao {

        public Integer getCodigoDoHotel() {
            return 1054;
        }
    }

    public class DescricaoDeHoteisOmnibeesCalloutStub implements ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesCallout {

        public void salvarLog() {return;}

        public ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesResponse obter(ObterDescricaoHoteisOmnibeesUseCase.IRequisicao requisicao) {
            return new DescricaoDeHoteisOmnibeesResponseStub();
        }
    }

    public class DescricaoDeHoteisOmnibeesResponseStub implements ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesResponse {

        public List<ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees> obterDescricaoQuartos() {
            return new List<ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees>{new QuartoOmnibeesStub()};
        }

        public List<String> obterUrlsDeImagensDoHotel() {
            List<String> urls = new List<String>();
            urls.add('https://imagem.com/Images/1/Property/12.jpg');
            urls.add('https://imagem.com/Images/1/Property/13.jpg');
            urls.add('https://imagem.com/Images/1/Property/14.jpg');
            urls.add('https://imagem.com/Images/1/Property/15.jpg');
            urls.add('https://imagem.com/Images/1/Property/16.jpg');

            return urls;
        }
    }

    public class QuartoOmnibeesStub implements ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees {

        public String obterDescriptiveText() {return 'Este é um texto de descrição qualquer';}
        public Integer obterMaxOccupancy() {return 4;}
        public Integer obterIdQuarto() {return 1645;}
        public List<String> obterRoomAmenities() {return new List<String>{'Ar Condicionado', 'Telefone', 'Área de Estar', 'Frigobar'};}
        public List<String> obterDescription() {return new List<String>{'Descrição 1', 'Descrição 2', 'Descrição 3', 'Descrição 4'};}
        public List<String> obterUrlImg() {return new List<String>{'https://imagem.com/Images/1/Property/12.jpg', 'https://imagem.com/Images/1/Property/13.jpg', 'https://imagem.com/Images/1/Property/14.jpg', 'https://imagem.com/Images/1/Property/15.jpg'};}
    }

    public class HorariosDeHoteisOmnibeesCallOutStub implements ObterDescricaoHoteisOmnibeesUseCase.IHorariosDeHoteisOmnibeesCallOut {

        public ObterDescricaoHoteisOmnibeesUseCase.IHorariosDeHoteisOmnibeesResponse pesquisarPorCodigoDoHotel(Integer codigoDoHotel) {
            return new HorariosDeHoteisOmnibeesResponseStub();
        }

        public void salvarLog() {return;}
    }

    public class HorariosDeHoteisOmnibeesResponseStub implements ObterDescricaoHoteisOmnibeesUseCase.IHorariosDeHoteisOmnibeesResponse {

        public ObterDescricaoHoteisOmnibeesUseCase.IHorariosOmnibees obterHorariosOmnibees() {
            return new HorariosOmnibeesStub();
        }
    }

    public class HorariosOmnibeesStub implements ObterDescricaoHoteisOmnibeesUseCase.IHorariosOmnibees {

        public String obterHoraDeCheckIn() {return '02:00 PM';}
        public String obterHoraDeCheckOut() {return '12:00 PM';}
    }

    public class ErroAoObterDescricaoDeHoteisOmnibeesCalloutStub implements ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesCallout {

        public ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesResponse obter(ObterDescricaoHoteisOmnibeesUseCase.IRequisicao requisicao) {
            return null;
        }

        public void salvarLog() {return;}
    }

    public class ErroAoObterDescricaoDeHoteisOmnibeesResponseStub implements ObterDescricaoHoteisOmnibeesUseCase.IDescricaoDeHoteisOmnibeesResponse {

        public List<ObterDescricaoHoteisOmnibeesUseCase.IQuartoOmnibees> obterDescricaoQuartos() {return null;}
        public List<String> obterUrlsDeImagensDoHotel() {return null;}
    }

    public class ErroAoObterHorariosDeHoteisOmnibeesCallOutStub implements ObterDescricaoHoteisOmnibeesUseCase.IHorariosDeHoteisOmnibeesCallOut {

        public ObterDescricaoHoteisOmnibeesUseCase.IHorariosDeHoteisOmnibeesResponse pesquisarPorCodigoDoHotel(Integer codigoDoHotel) {
            return null;
        }

        public void salvarLog() {return;}
    }

}