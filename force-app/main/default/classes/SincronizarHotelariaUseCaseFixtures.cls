@IsTest
public class SincronizarHotelariaUseCaseFixtures {
    public static Administracao_Hotelaria__c criarCidade (String nome) {
        Administracao_Hotelaria__c cidade = new Administracao_Hotelaria__c();

        cidade.Ativo__c = true;
        cidade.Id_da_Cidade_Omnibees__c = '938341';
        cidade.Estado_Omnibees__c = 'São Paulo';
        cidade.Id_do_Estado_Omnibees__c = '391847';
        cidade.Pais_Omnibees__c = 'Brasil';
        cidade.Id_do_Pais_Omnibees__c = '810416';

        cidade.Cidade_Omnibees__c = nome;
        cidade.RecordTypeId = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName()
            .get('Cidades')
            .getRecordTypeId();

        return cidade;
    }

    public static Administracao_Hotelaria__c criarHotel (String nome, Id idDaLocalizacao) {
        Administracao_Hotelaria__c hotel = new Administracao_Hotelaria__c();

        hotel.Ativo__c = true;
        hotel.Id_do_hotel_Omnibees__c = '739193';
        hotel.Descricao_do_Hotel_Omnibees__c = 'Este é um dos melhores hotéis para se hospedar em São Paulo.';

        hotel.Hotel_Omnibees__c = nome;
        hotel.Localizacao__c = idDaLocalizacao;

        hotel.RecordTypeId = Schema.SObjectType.Administracao_Hotelaria__c
            .getRecordTypeInfosByDeveloperName()
            .get('Hoteis')
            .getRecordTypeId();

        return hotel;
    }

    public static List<Integer> criarListaComUnicoEstado () {
        return new List<Integer> { 391847 };
    }

    public static List<Integer> criarListaComVariosEstados (Integer quantidadeDeEstados) {
        List<Integer> codigosDosEstados = new List<Integer>();

        for (Integer codigoDoEstado = 1; codigoDoEstado <= quantidadeDeEstados; codigoDoEstado++) {
            codigosDosEstados.add(codigoDoEstado);
        }

        return codigosDosEstados;
    }

    public class PesquisarHoteisCalloutStub implements SincronizarHotelariaUseCase.PesquisarHoteisCalloutOmnibees {
        private SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees pesquisarHoteisResponse;

        public PesquisarHoteisCalloutStub (SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees pesquisarHoteisResponse) {
            this.pesquisarHoteisResponse = pesquisarHoteisResponse;
        }

        public SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees pesquisarPorCodigoDoEstado (Integer codigoDoEstado) {
            return pesquisarHoteisResponse;
        }

        public void salvarLog () {}
    }

    public class NenhumHotelResponseStub implements SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees {
        public List<SincronizarHotelariaUseCase.PropriedadeOmnibees> obterPropriedades () {
            return new List<SincronizarHotelariaUseCase.PropriedadeOmnibees>();
        }
    }

    public class UnicoHotelResponseStub implements SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees {
        public List<SincronizarHotelariaUseCase.PropriedadeOmnibees> obterPropriedades () {
            return new List<SincronizarHotelariaUseCase.PropriedadeOmnibees> {
                new PalacioTangaraStub()
            };
        }
    }

    public class DoisHoteisDeMesmaCidadeResponseStub implements SincronizarHotelariaUseCase.PesquisarHoteisRespostaOmnibees {
        public List<SincronizarHotelariaUseCase.PropriedadeOmnibees> obterPropriedades () {
            return new List<SincronizarHotelariaUseCase.PropriedadeOmnibees> {
                new GranHyattStub(),
                new PalacioTangaraStub()
            };
        }
    }

    public class PalacioTangaraStub implements SincronizarHotelariaUseCase.PropriedadeOmnibees {
        public String obterNomeDoHotel () {
            return 'Palácio Tangará';
        }

        public String obterDescricaoDoHotel () {
            return 'Este é um dos melhores hotéis para se hospedar em São Paulo.';
        }

        public Integer obterCodigoDoHotel () {
            return 739193;
        }

        public String obterNomeDaCidade () {
            return 'São Paulo';
        }

        public Integer obterCodigoDaCidade () {
            return 938341;
        }

        public String obterNomeDoEstado () {
            return 'São Paulo';
        }

        public Integer obterCodigoDoEstado () {
            return 391847;
        }

        public String obterNomeDoPais () {
            return 'Brasil';
        }

        public Integer obterCodigoDoPais () {
            return 810416;
        }
    }

    public class GranHyattStub implements SincronizarHotelariaUseCase.PropriedadeOmnibees {
        public String obterNomeDoHotel () {
            return 'Gran Hyatt';
        }

        public String obterDescricaoDoHotel () {
            return 'Este é um hotel 5 estrelas.';
        }

        public Integer obterCodigoDoHotel () {
            return 381957;
        }

        public String obterNomeDaCidade () {
            return 'São Paulo';
        }

        public Integer obterCodigoDaCidade () {
            return 938341;
        }

        public String obterNomeDoEstado () {
            return 'São Paulo';
        }

        public Integer obterCodigoDoEstado () {
            return 391847;
        }

        public String obterNomeDoPais () {
            return 'Brasil';
        }

        public Integer obterCodigoDoPais () {
            return 810416;
        }
    }
}