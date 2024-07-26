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

    public void executar (List<Administracao_Hotelaria__c> listaDeAdministracaoHotelaria) {
        List<Sinonimo__c> sinonimos = new List<Sinonimo__c>();

        for (Administracao_Hotelaria__c administracaoHotelaria : listaDeAdministracaoHotelaria) {
            // Kaiser - OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
            // Só deve inserir Sinonimo para Cidades e Hoteis (Alinhado com Leo Lima)
            if(administracaoHotelaria.RecordTypeId == AdministracaoHotelariaTipoDeRegistro.CIDADES ||
               administracaoHotelaria.RecordTypeId == AdministracaoHotelariaTipoDeRegistro.HOTEIS ||
               administracaoHotelaria.RecordTypeId == AdministracaoHotelariaTipoDeRegistro.BAIRROS){
                Sinonimo__c sinonimo = sinonimoFactory.criarSinonimo(administracaoHotelaria);
                sinonimos.add(sinonimo);                
               }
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

            if (administracaoHotelaria.RecordTypeId == AdministracaoHotelariaTipoDeRegistro.BAIRROS) {
                return administracaoHotelaria.Bairro__c;
            }

            return null;
        }

        private Sinonimo__c criarSinonimo (Administracao_Hotelaria__c administracaoHotelaria) {
            Sinonimo__c sinonimo = new Sinonimo__c();

            sinonimo.Ativo__c = true;
            sinonimo.Administracao_Hotelaria__c = administracaoHotelaria.Id;

            sinonimo.Name = obterNomeDoSinonimo(administracaoHotelaria);            
            
            return sinonimo;
        }
    }
}