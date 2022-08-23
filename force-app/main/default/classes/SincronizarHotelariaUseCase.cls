public class SincronizarHotelariaUseCase {
    private PesquisarHoteisCalloutOmnibees pesquisarHoteisCalloutOmnibees;
    private AdministracaoHotelariaRepository administracaoHotelariaRepository;

    public SincronizarHotelariaUseCase (
        PesquisarHoteisCalloutOmnibees pesquisarHoteisCalloutOmnibees,
        AdministracaoHotelariaRepository administracaoHotelariaRepository
    ) {
        this.pesquisarHoteisCalloutOmnibees = pesquisarHoteisCalloutOmnibees;
        this.administracaoHotelariaRepository = administracaoHotelariaRepository;
    }

    public void executar (List<Integer> codigosDosEstados) {
        for (Integer codigoDoEstado : codigosDosEstados) {
            SincronizarHotelariaPorEstadoEnfileirado trabalho = new SincronizarHotelariaPorEstadoEnfileirado(
                codigoDoEstado,
                pesquisarHoteisCalloutOmnibees,
                administracaoHotelariaRepository    
            );

            System.enqueueJob(trabalho);
        }
    }

    private class SincronizarHotelariaPorEstadoEnfileirado implements Queueable, Database.AllowsCallouts {
        private Log log;
        private AdministracaoHotelariaFactory administracaoHotelariaFactory;

        private Integer codigoDoEstado;
        private PesquisarHoteisCalloutOmnibees pesquisarHoteisCalloutOmnibees;
        private AdministracaoHotelariaRepository administracaoHotelariaRepository;

        public SincronizarHotelariaPorEstadoEnfileirado (
            Integer codigoDoEstado,
            PesquisarHoteisCalloutOmnibees pesquisarHoteisCalloutOmnibees,
            AdministracaoHotelariaRepository administracaoHotelariaRepository
        ) {
            this.log = new Log();
            this.administracaoHotelariaFactory = new AdministracaoHotelariaFactory();

            this.codigoDoEstado = codigoDoEstado;
            this.pesquisarHoteisCalloutOmnibees = pesquisarHoteisCalloutOmnibees;
            this.administracaoHotelariaRepository = administracaoHotelariaRepository;
        }

        private List<PropriedadeOmnibees> filtrarPropriedadesComCidadesDuplicadas (List<PropriedadeOmnibees> propriedades) {
            Map<Integer, PropriedadeOmnibees> propriedadesPorCodigoDaCidade = new Map<Integer, PropriedadeOmnibees>();

            for (PropriedadeOmnibees propriedade : propriedades) {
                Integer codigoDaCidade = propriedade.obterCodigoDaCidade();

                if (!propriedadesPorCodigoDaCidade.containsKey(codigoDaCidade)) {
                    propriedadesPorCodigoDaCidade.put(codigoDaCidade, propriedade);
                }
            }

            return propriedadesPorCodigoDaCidade.values();
        }

        private List<Administracao_Hotelaria__c> criarHoteis (
            List<PropriedadeOmnibees> propriedades,
            Map<Integer, Id> idsDeCidadePorCodigo
        ) {
            List<Administracao_Hotelaria__c> hoteis = new List<Administracao_Hotelaria__c>();

            for (PropriedadeOmnibees propriedade : propriedades) {
                Id idDaCidade = idsDeCidadePorCodigo.get(propriedade.obterCodigoDaCidade());

                Administracao_Hotelaria__c administracaoHotelaria = administracaoHotelariaFactory.criarHotel(idDaCidade, propriedade);

                hoteis.add(administracaoHotelaria);
            }

            return hoteis;            
        }

        private List<Administracao_Hotelaria__c> criarCidadesSemDuplicacoes (List<PropriedadeOmnibees> propriedades) {
            List<Administracao_Hotelaria__c> cidades = new List<Administracao_Hotelaria__c>();

            for (PropriedadeOmnibees propriedade : filtrarPropriedadesComCidadesDuplicadas(propriedades)) {
                Administracao_Hotelaria__c administracaoHotelaria = administracaoHotelariaFactory.criarCidade(propriedade);

                cidades.add(administracaoHotelaria);
            }

            return cidades;
        }

        private Map<Integer, Id> criarMapaDeIdsDeCidadePorCodigo (List<Administracao_Hotelaria__c> cidades) {
            Map<Integer, Id> idsDeCidadePorCodigo = new Map<Integer, Id>();

            for (Administracao_Hotelaria__c cidade : cidades) {
                Integer codigoDaCidade = Integer.valueOf(cidade.Id_da_Cidade_Omnibees__c);

                idsDeCidadePorCodigo.put(codigoDaCidade, cidade.Id);
            }

            return idsDeCidadePorCodigo;
        }

        public void execute (QueueableContext context) {
            try {
                PesquisarHoteisRespostaOmnibees respostaDePesquisaDeHoteis = pesquisarHoteisCalloutOmnibees.pesquisarPorCodigoDoEstado(codigoDoEstado);

                pesquisarHoteisCalloutOmnibees.salvarLog();

                List<PropriedadeOmnibees> propriedades = respostaDePesquisaDeHoteis.obterPropriedades();

                if (propriedades.isEmpty()) {
                    return;
                }

                List<Administracao_Hotelaria__c> cidades = criarCidadesSemDuplicacoes(propriedades);

                administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDaCidade(cidades);

                Map<Integer, Id> idsDeCidadePorCodigo = criarMapaDeIdsDeCidadePorCodigo(cidades);

                List<Administracao_Hotelaria__c> hoteis = criarHoteis(
                    propriedades,
                    idsDeCidadePorCodigo
                );
                
                administracaoHotelariaRepository.inserirOuAtualizarPorCodigoDoHotel(hoteis);
            } catch (Exception ex) {
                log.excecao(ex);
            }
        }
    }
    
    class AdministracaoHotelariaFactory {
        public Administracao_Hotelaria__c criarCidade (PropriedadeOmnibees propriedade) {
            Administracao_Hotelaria__c administracaoHotelaria = new Administracao_Hotelaria__c();

            administracaoHotelaria.Cidade_Omnibees__c = propriedade.obterNomeDaCidade();

            administracaoHotelaria.Id_da_Cidade_Omnibees__c = String.valueOf(propriedade.obterCodigoDaCidade());

            administracaoHotelaria.Estado_Omnibees__c = String.valueOf(propriedade.obterNomeDoEstado());
            administracaoHotelaria.Id_do_Estado_Omnibees__c = String.valueOf(propriedade.obterCodigoDoEstado());

            administracaoHotelaria.Pais_Omnibees__c = String.valueOf(propriedade.obterNomeDoPais());
            administracaoHotelaria.Id_do_Pais_Omnibees__c = String.valueOf(propriedade.obterCodigoDoPais());

            administracaoHotelaria.Ativo__c = true;
            administracaoHotelaria.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.CIDADES;

            return administracaoHotelaria;
        }

        public Administracao_Hotelaria__c criarHotel (Id idDaCidade, PropriedadeOmnibees propriedade) {
            Administracao_Hotelaria__c administracaoHotelaria = new Administracao_Hotelaria__c();

            administracaoHotelaria.Hotel_Omnibees__c = propriedade.obterNomeDoHotel();

            administracaoHotelaria.Localizacao__c = idDaCidade;

            administracaoHotelaria.Descricao_do_Hotel_Omnibees__c = propriedade.obterDescricaoDoHotel();
            administracaoHotelaria.Id_do_hotel_Omnibees__c = String.valueOf(propriedade.obterCodigoDoHotel());

            administracaoHotelaria.Ativo__c = true;
            administracaoHotelaria.RecordTypeId = AdministracaoHotelariaTipoDeRegistro.HOTEIS;

            return administracaoHotelaria;
        }
    }

    public interface PesquisarHoteisCalloutOmnibees {
        void salvarLog();
        PesquisarHoteisRespostaOmnibees pesquisarPorCodigoDoEstado(Integer codigoDoEstado);
    }

    public interface PesquisarHoteisRespostaOmnibees {
        List<PropriedadeOmnibees> obterPropriedades();
    }

    public interface PropriedadeOmnibees {
        String obterNomeDoHotel();
        String obterDescricaoDoHotel();
        Integer obterCodigoDoHotel();

        String obterNomeDaCidade();
        Integer obterCodigoDaCidade();

        String obterNomeDoEstado();
        Integer obterCodigoDoEstado();

        String obterNomeDoPais();
        Integer obterCodigoDoPais();
    }
}