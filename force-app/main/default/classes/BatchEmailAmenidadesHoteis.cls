/* -------------------------------------------------------------------------
* Autor....: Benedito Reis Junior - Deloitte
* Data.....: 27/09/2022
* Objetivo.: Atualizar o email e as amenidades de todos os hotéis na base do Salesforce
* US 2417125 - API SAP - Sincronização hotel
*  -------------------------------------------------------------------------
*/
public without sharing class BatchEmailAmenidadesHoteis implements Database.Batchable<sObject>, Database.AllowsCallouts{

    private Log log;
    private AdministracaoHotelariaRepository administracaoHotelariaRepo;
    private DescricaoDeHoteisOmnibeesCallout descricaoDeHoteisOmnibeesCallout;
    private List<Amenidade__c> amenidades = new List<Amenidade__c>();

    public BatchEmailAmenidadesHoteis() {
        this.log = new Log();
        this.administracaoHotelariaRepo = new AdministracaoHotelariaRepository();
        this.descricaoDeHoteisOmnibeesCallout = new DescricaoDeHoteisOmnibeesCallout(this.log);
    }

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        return administracaoHotelariaRepo.obterTodosHoteis();
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> listHoteis) {
        try {

            List<Administracao_Hotelaria__c> listaHoteisAtualizar = new List<Administracao_Hotelaria__c>();

            for(Administracao_Hotelaria__c hotel : listHoteis) {

                DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse infoHotel = descricaoDeHoteisOmnibeesCallout.obter(Integer.valueOf(hotel.Id_do_hotel_Omnibees__c));

                DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents informacoesAdicionais = infoHotel?.obterInformacoesAdicionais();

                List<String> urlsDeImagens = infoHotel?.obterUrlsDeImagensDoHotel();

                if(informacoesAdicionais == null) {
                    continue;
                }

                preencherInformacoes(hotel, informacoesAdicionais, listaHoteisAtualizar, urlsDeImagens);
            }

            if(!listaHoteisAtualizar.isEmpty()) {
                administracaoHotelariaRepo.inserirOuAtualizarPorCodigoDoHotel(listaHoteisAtualizar);
            }
            
            if(this.amenidades.size() > 0) Database.upsert(amenidades, false);

        } catch (Exception ex) {
            throw new BatchEmailAmenidadesHoteisException(ex);
        }
    }

    public void finish(Database.BatchableContext bc) {
         if(!Test.isRunningTest()){
            BatchSincronizacaoHoteisSAP batchSincronizacaoHoteisSAP = new BatchSincronizacaoHoteisSAP();
            Id batchIdSincronizacaoHoteisSAP = Database.executeBatch(batchSincronizacaoHoteisSAP, 50);
         }
    }

    private void preencherInformacoes (Administracao_Hotelaria__c hotel, DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents informacoesAdicionais, List<Administracao_Hotelaria__c> listaHoteisAtualizar, List<String> urlsDeImagens) {
        String amenidades = obterAmenidades(informacoesAdicionais);
        String email      = obterEmailHotel(informacoesAdicionais);
        String redeHoteleira = informacoesAdicionais.HotelRef.ChainName;

        if(String.isNotBlank(amenidades) || String.isNotBlank(email) || String.isNotBlank(redeHoteleira)){
            Administracao_Hotelaria__c hotelNovo = new Administracao_Hotelaria__c();
            hotelNovo.Id                      = hotel.Id;
            hotelNovo.Amenidades__c           = amenidades;
<<<<<<< HEAD
            hotelNovo.AmenidadesSimplificadas__c = simplificarAmenidades(amenidades);
            hotelNovo.Email_hotel_Omnibees__c = email;
            hotelNovo.Id_do_Hotel_Omnibees__c = hotel.Id_do_hotel_Omnibees__c;
            hotelNovo.Rede_do_hotel_Omnibees__c = String.isNotBlank(redeHoteleira) ? redeHoteleira : hotel.Rede_do_hotel_Omnibees__c;
=======
            hotelNovo.Email_hotel_Omnibees__c = email;
            hotelNovo.Id_do_Hotel_Omnibees__c = hotel.Id_do_hotel_Omnibees__c;
            hotelNovo.Rede_do_hotel_Omnibees__c       = String.isNotBlank(redeHoteleira) ? redeHoteleira : hotel.Rede_do_hotel_Omnibees__c;
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
            hotelNovo.URLsDeImagens__c        = JSON.serialize(urlsDeImagens);
            listaHoteisAtualizar.add(hotelNovo);
        }

    }

<<<<<<< HEAD
    private String simplificarAmenidades(String amenidadesJSON){

        if(String.isEmpty(amenidadesJSON)) return null;

        Map<String, Object> amenidadesMap = (Map<String, Object>) JSON.deserializeUntyped(amenidadesJSON);

        List<Object> roomAmenities = (List<Object>) amenidadesMap.get('RoomAmenities');
        List<Object> hotelAmenities = (List<Object>) amenidadesMap.get('HotelAmenities');

        List<String> amenidadesQuarto = new List<String>();
        List<String> amenidadesHotel = new List<String>();

        for (Object item : roomAmenities) {
            Map<String, Object> amenidade = (Map<String, Object>) item;
            String nome = (String) amenidade.get('RoomAmenity');
            amenidadesQuarto.add(nome);
        }

        for (Object item : hotelAmenities) {
        Map<String, Object> amenidade = (Map<String, Object>) item;
        String nome = (String) amenidade.get('HotelAmenity');
        amenidadesHotel.add(nome);
        }

        String amenidadesQuartoConcatenadas = amenidadesQuarto.size() > 0 ? 'Amenidades Quarto: ' + String.join(amenidadesQuarto, ', ') : '';
        String amenidadesHotelConcatenadas = amenidadesHotel.size() > 0 ? ' Amenidades Hotel: ' + String.join(amenidadesHotel, ', ') : '';

        String resultado = amenidadesQuartoConcatenadas + amenidadesHotelConcatenadas;

        return resultado;

    }

=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    private String obterEmailHotel(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent) {
        String emailHotel ='';
        if(temEmail(hotelDescriptiveContent)){
            emailHotel = hotelDescriptiveContent.HotelInfo.OwnershipManagementInfosType.OwnershipManagementInfo[0].Emails[0];
        }
        return emailHotel;
    }

    private Boolean temGuestRooms(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent){

        List<DescricaoDeHoteisOmnibeesCallout.GuestRooms> gr = hotelDescriptiveContent?.FacilityInfo?.GuestRoomsType?.GuestRooms;

        if(gr == null || gr.size() == 0) {return false;}

        return true;
    }

    private Boolean temEmail(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent){

        List<DescricaoDeHoteisOmnibeesCallout.OwnershipManagementInfo> osmi = hotelDescriptiveContent?.HotelInfo?.OwnershipManagementInfosType?.OwnershipManagementInfo;
        if(osmi == null || osmi.size() == 0) { return false;}

        if(osmi.get(0).Emails == null || osmi.get(0).Emails.get(0) == null) {return false;}

        return true;
    }

    private Boolean temRoomAmenities(DescricaoDeHoteisOmnibeesCallout.GuestRooms quartoOmnibees){

        List<DescricaoDeHoteisOmnibeesCallout.RoomAmenity> ra = quartoOmnibees?.AmenitiesType?.RoomAmenities;

        if(ra == null || ra.size() == 0) {return false;}

        return true;
    }

    private String obterAmenidades(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent) {
        Retorno retorno = new Retorno();
        List<HotelAmenity> HotelAmenities = new List<HotelAmenity>();
        List<RoomAmenity> RoomAmenities = new List<RoomAmenity>();
        Map<String, RoomAmenity> mapRoomAmenities = new Map<String, RoomAmenity>();

        if(hotelDescriptiveContent.HotelInfo.HotelAmenities!=null){
            for(DescricaoDeHoteisOmnibeesCallout.HotelAmenity comodidadeDoHotelOmnibees : hotelDescriptiveContent.HotelInfo.HotelAmenities) {
                HotelAmenity HotelAmenity = new HotelAmenity();
                HotelAmenity.Code = comodidadeDoHotelOmnibees.Code;
                HotelAmenity.HotelAmenity = comodidadeDoHotelOmnibees.HotelAmenity;
                HotelAmenities.add(HotelAmenity);

                Amenidade__c amenidade = new Amenidade__c();
                amenidade.Codigo__c = Integer.valueOf(comodidadeDoHotelOmnibees.Code);
                amenidade.Name = comodidadeDoHotelOmnibees.HotelAmenity;
                amenidade.RecordTypeId = AmenidadeTipoDeRegistro.HOTEL;
                amenidade.CodigoTipo__c = amenidade.Codigo__c + 'Hotel';
                this.amenidades.add(amenidade);
            }
        }

        if(temGuestRooms(hotelDescriptiveContent)){
            for(DescricaoDeHoteisOmnibeesCallout.GuestRooms quartoOmnibees : hotelDescriptiveContent.FacilityInfo.GuestRoomsType.GuestRooms) {
                if(temRoomAmenities(quartoOmnibees)){
                    for(DescricaoDeHoteisOmnibeesCallout.RoomAmenity comodidadeDoQuartoOmnibees : quartoOmnibees.AmenitiesType.RoomAmenities) {

                        if (!mapRoomAmenities.containsKey(comodidadeDoQuartoOmnibees.Code)){
                            RoomAmenity RoomAmenity = new RoomAmenity();
                            RoomAmenity.Code = comodidadeDoQuartoOmnibees.Code;
                            RoomAmenity.RoomAmenity = comodidadeDoQuartoOmnibees.RoomAmenity;

                            mapRoomAmenities.put(comodidadeDoQuartoOmnibees.Code, RoomAmenity);
                            RoomAmenities.add(RoomAmenity);

                            Amenidade__c amenidade = new Amenidade__c();
                            amenidade.Codigo__c = Integer.valueOf(comodidadeDoQuartoOmnibees.Code);
                            amenidade.Name = comodidadeDoQuartoOmnibees.RoomAmenity;
                            amenidade.RecordTypeId = AmenidadeTipoDeRegistro.QUARTO;
                            amenidade.CodigoTipo__c = amenidade.Codigo__c + 'Quarto';
                            this.amenidades.add(amenidade);
                        }
                    }
                }
            }
        }

        if(HotelAmenities !=null){retorno.HotelAmenities = HotelAmenities;}
        if(RoomAmenities  !=null){retorno.RoomAmenities  = RoomAmenities;}

           return JSON.serialize(retorno);
    }


    private class Retorno {
        private List<HotelAmenity> HotelAmenities;
        private List<RoomAmenity> RoomAmenities;
    }

    private class HotelAmenity {
        private String Code;
        private String HotelAmenity;
    }

    private class RoomAmenity {
        private String Code;
        private String RoomAmenity;
    }

    public class BatchEmailAmenidadesHoteisException extends Exception {}
}