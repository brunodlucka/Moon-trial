public class ConsultarDestinosUseCase {

    SinonimoRepository sinonimoRepo;

    public ConsultarDestinosUseCase() {
        this.sinonimoRepo = new SinonimoRepository();
    }

    public DetalhesSinonimosDTO consultarSinonimos (String nomeSinonimo) {
        List<Sinonimo__c> sinonimos = sinonimoRepo.obterSinonimosPrincipaisPor(nomeSinonimo);
        DetalhesSinonimosDTO detalhesSinonimos = new DetalhesSinonimosDTO();
        detalhesSinonimos.converterDa(sinonimos);

        return detalhesSinonimos;
    }


    public class DetalhesSinonimosDTO {
        @AuraEnabled public List<SinonimoDTO> destinos {get; set;}

        public DetalhesSinonimosDTO() {
            this.destinos = new List<SinonimoDTO>();
        }

        public void converterDa(List<Sinonimo__c> sinonimos) {
            for(Sinonimo__c sinonimo : sinonimos) {
                SinonimoDTO sinonimoDTO = new SinonimoDTO();
                sinonimoDTO.id = sinonimo.Id;
                sinonimoDTO.nome = sinonimo.Name;
                sinonimoDTO.nomePadrao = sinonimo.Nome_padrao__c;
                sinonimoDTO.tipoRegistro = sinonimo.Administracao_Hotelaria__r.RecordType.Name;
                sinonimoDTO.nomeApiTipoRegistro = sinonimo.Administracao_Hotelaria__r.RecordType.DeveloperName;
                sinonimoDTO.tipoRegistroId = sinonimo.Administracao_Hotelaria__r.RecordTypeId;
                if(sinonimo.Administracao_Hotelaria__r.RecordTypeId == Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Hotéis').getRecordTypeId() ){
                    sinonimoDTO.nomeHotel = sinonimo.Administracao_Hotelaria__r.Hotel_Omnibees__c;
                    sinonimoDTO.hotelId = sinonimo.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c;

                    if(sinonimo.Administracao_Hotelaria__r.Localizacao__r.Bairro__c != null){

                        sinonimoDTO.cidadeId   = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Id_da_cidade_Omnibees__c;
                        sinonimoDTO.estadoId   = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Id_do_estado_Omnibees__c;
                        sinonimoDTO.paisId     = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Id_do_pais_Omnibees__c;
                        sinonimoDTO.nomePais   = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Pais_Omnibees__c;
                        sinonimoDTO.nomeCidade = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Cidade_Omnibees__c;
                        sinonimoDTO.nomeEstado = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Localizacao__r.Estado_Omnibees__c;
                        
                        sinonimoDTO.localizacao = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Bairro__c + ', ' + sinonimoDTO.nomeCidade + ', ' + sinonimoDTO.nomeEstado
                        + ', ' + sinonimoDTO.nomePais;

                    }else {
                        sinonimoDTO.cidadeId   = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Id_da_cidade_Omnibees__c;
                        sinonimoDTO.estadoId   = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Id_do_estado_Omnibees__c;
                        sinonimoDTO.paisId     = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Id_do_pais_Omnibees__c;
                        sinonimoDTO.nomePais   =  sinonimo.Administracao_Hotelaria__r.Localizacao__r.Pais_Omnibees__c;
                        sinonimoDTO.nomeCidade = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Cidade_Omnibees__c;
                        sinonimoDTO.nomeEstado = sinonimo.Administracao_Hotelaria__r.Localizacao__r.Estado_Omnibees__c;

                        sinonimoDTO.localizacao = sinonimoDTO.nomeCidade + ', ' + sinonimoDTO.nomeEstado + ', ' + sinonimoDTO.nomePais;
                    }


                } else if(sinonimo.Administracao_Hotelaria__r.RecordTypeId == Schema.SObjectType.Administracao_Hotelaria__c.getRecordTypeInfosByName().get('Cidades').getRecordTypeId()){
                    sinonimoDTO.cidadeId   = sinonimo.Administracao_Hotelaria__r.Id_da_cidade_Omnibees__c;
                    sinonimoDTO.estadoId   = sinonimo.Administracao_Hotelaria__r.Id_do_estado_Omnibees__c;
                    sinonimoDTO.paisId     = sinonimo.Administracao_Hotelaria__r.Id_do_pais_Omnibees__c;
                    sinonimoDTO.nomeCidade = sinonimo.Administracao_Hotelaria__r.Cidade_Omnibees__c;
                    sinonimoDTO.nomeEstado = sinonimo.Administracao_Hotelaria__r.Estado_Omnibees__c;
                    sinonimoDTO.nomePais   = sinonimo.Administracao_Hotelaria__r.Pais_Omnibees__c;

                    sinonimoDTO.localizacao = sinonimoDTO.nomeEstado + ', ' + sinonimoDTO.nomePais;

                }

                this.destinos.add(sinonimoDTO);
            }
        }
    }

    public class SinonimoDTO {
        @AuraEnabled public String id;
        @AuraEnabled public String nome;
        @AuraEnabled public String nomePadrao;
        @AuraEnabled public String localizacao;
        @AuraEnabled public String nomeCidade;
        @AuraEnabled public String nomeEstado;
        @AuraEnabled public String nomePais;
        @AuraEnabled public String nomeHotel;
        @AuraEnabled public String cidadeId;
        @AuraEnabled public String estadoId;
        @AuraEnabled public String paisId;
        @AuraEnabled public String hotelId;
        @AuraEnabled public String tipoRegistro;
        @AuraEnabled public String tipoRegistroId;
        @AuraEnabled public String nomeApiTipoRegistro;
    }
}