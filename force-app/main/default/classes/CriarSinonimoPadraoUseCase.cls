public class CriarSinonimoPadraoUseCase {
    private SinonimoFactory sinonimoFactory;
    private SinonimoRepository sinonimoRepository;
    private AdministracaoHotelariaRepository administracaoHotelariaRepository;

    public CriarSinonimoPadraoUseCase (
        SinonimoRepository sinonimoRepository,
        AdministracaoHotelariaRepository administracaoHotelariaRepository
    ) {
        this.sinonimoFactory = new SinonimoFactory();
        this.sinonimoRepository = sinonimoRepository;
        this.administracaoHotelariaRepository = administracaoHotelariaRepository;
    }

    private List<Id> montarListaDeIdsDeAdministracaoHotelaria (List<Administracao_Hotelaria__c> listaDeAdministracaoHotelaria) {
        List<Id> idsDeAdministracaoHotelaria = new List<Id>();

        for (Administracao_Hotelaria__c administracaoHotelaria : listaDeAdministracaoHotelaria) {
            idsDeAdministracaoHotelaria.add(administracaoHotelaria.Id);
        }

        return idsDeAdministracaoHotelaria;
    }

    private List<Administracao_Hotelaria__c> filtrarListaDeAdministracaoHotelariaSemSinonimo (List<Administracao_Hotelaria__c> listaDeAdministracaoHotelaria) {
        List<Administracao_Hotelaria__c> listaDeAdministracaoHotelariaComSinonimos = administracaoHotelariaRepository.obterComSinonimos(
            montarListaDeIdsDeAdministracaoHotelaria(listaDeAdministracaoHotelaria)
        );

        List<Administracao_Hotelaria__c> listaDeAdministracaoHotelariaSemSinonimo = new List<Administracao_Hotelaria__c>();

        for (Administracao_Hotelaria__c administracaoHotelaria : listaDeAdministracaoHotelariaComSinonimos) {
            if (administracaoHotelaria.Sinonimos__r.isEmpty()) {
                listaDeAdministracaoHotelariaSemSinonimo.add(administracaoHotelaria);
            }
        }

        return listaDeAdministracaoHotelariaSemSinonimo;
    }

    public void executar (List<Administracao_Hotelaria__c> listaDeAdministracaoHotelaria) {
        List<Administracao_Hotelaria__c> listaDeAdministracaoHotelariaSemSinonimo = filtrarListaDeAdministracaoHotelariaSemSinonimo(listaDeAdministracaoHotelaria);

        if (listaDeAdministracaoHotelariaSemSinonimo.isEmpty()) {
            return;
        }

        List<Sinonimo__c> sinonimos = new List<Sinonimo__c>();

        for (Administracao_Hotelaria__c administracaoHotelaria : listaDeAdministracaoHotelariaSemSinonimo) {
            Sinonimo__c sinonimo = sinonimoFactory.criarSinonimoPadrao(administracaoHotelaria);
            
            sinonimos.add(sinonimo);
        }

        sinonimoRepository.cadastrar(sinonimos);
    }

    private class SinonimoFactory {
        private String obterNomeDoSinonimo (Administracao_Hotelaria__c administracaoHotelaria) {
            if (administracaoHotelaria.RecordTypeId == AdministracaoHotelariaTipoDeRegistro.CIDADES) {
                return administracaoHotelaria.Cidade_Omnibees__c;
            }
            
            if (administracaoHotelaria.RecordTypeId == AdministracaoHotelariaTipoDeRegistro.HOTEIS) {
                return administracaoHotelaria.Hotel_Omnibees__c;
            }

            return null;
        }

        private Sinonimo__c criarSinonimoPadrao (Administracao_Hotelaria__c administracaoHotelaria) {
            Sinonimo__c sinonimo = new Sinonimo__c();

            sinonimo.Ativo__c = true;
            sinonimo.Administracao_Hotelaria__c = administracaoHotelaria.Id;

            sinonimo.Name = obterNomeDoSinonimo(administracaoHotelaria);            
            
            return sinonimo;
        }
    }
}