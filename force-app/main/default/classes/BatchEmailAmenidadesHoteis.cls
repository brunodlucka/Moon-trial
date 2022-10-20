/* -------------------------------------------------------------------------
* Autor....: Benedito Reis Junior - Deloitte
* Data.....: 27/09/2022
* Objetivo.: Atualizar o email e as amenidades de todos os hotéis na base do Salesforce
* US 2417125 - API SAP - Sincronização hotel
*  -------------------------------------------------------------------------
*/
public without sharing class BatchEmailAmenidadesHoteis implements Database.Batchable<sObject>, Database.AllowsCallouts{

    private Log log;
    public class BatchEmailAmenidadesHoteisException extends Exception {}

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        return new administracaoHotelariaRepository().obterTodosHoteis();
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> listHoteis) {
        List<Administracao_Hotelaria__c> listaHoteisAtualizar = new List<Administracao_Hotelaria__c>();

        for(Administracao_Hotelaria__c hotel : listHoteis) {
            DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse retornoAmenidadesEmail = obterAmenidadesEmail(hotel.Id_do_hotel_Omnibees__c);
            if(retornoAmenidadesEmail==null){continue;}
            listaHoteisAtualizar = montarListaAmenidadesEmailHotel(hotel, retornoAmenidadesEmail, listaHoteisAtualizar);
           }
        if(!listaHoteisAtualizar.isEmpty()){
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoHotel(listaHoteisAtualizar);
            } catch (Exception ex) {
                new Log().excecao(ex);
                throw new BatchEmailAmenidadesHoteisException('Não foi possível inserir/atualizar Email e Amenidades dos hotéis.', ex);
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
         if(!Test.isRunningTest()){
            BatchSincronizacaoHoteisSAP batchSincronizacaoHoteisSAP = new BatchSincronizacaoHoteisSAP();
            Id batchIdSincronizacaoHoteisSAP = Database.executeBatch(batchSincronizacaoHoteisSAP,50);
         }
    }

    public static DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse obterAmenidadesEmail (String IdHotelOmnibees) {
        Log log = new Log();
        try {
            DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse response = new DescricaoDeHoteisOmnibeesCallout(log).obter(Integer.valueOf(IdHotelOmnibees));
            return response;
        } catch (Exception ex) {
            new Log().excecao(ex);
            new BatchEmailAmenidadesHoteisException('BatchEmailAmenidadesHoteis.obterAmenidadesEmail.', ex);
        }
        return null;
    }

    public static List<Administracao_Hotelaria__c> montarListaAmenidadesEmailHotel (Administracao_Hotelaria__c hotel,
                                                                                      DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveInfoResponse retornoAmenidadesEmail,
                                                                                      List<Administracao_Hotelaria__c> listaHoteisAtualizar) {
        String amenidades='';
        String email='';

        if(retornoAmenidadesEmail.HotelDescriptiveContentsType!=null){
            if(retornoAmenidadesEmail.HotelDescriptiveContentsType.HotelDescriptiveContents[0]!=null){
                amenidades = obterAmenidades(retornoAmenidadesEmail.HotelDescriptiveContentsType.HotelDescriptiveContents[0]);
                email      = obterEmailHotel(retornoAmenidadesEmail.HotelDescriptiveContentsType.HotelDescriptiveContents[0]);

                if(amenidades!='' || email!=''){
                    Administracao_Hotelaria__c hotelNovo = new Administracao_Hotelaria__c();
                    hotelNovo.Id                      = hotel.Id;
                    hotelNovo.Amenidades__c           = amenidades;
                    hotelNovo.Email_hotel_Omnibees__c = email;
                    hotelNovo.Id_do_Hotel_Omnibees__c = hotel.Id_do_hotel_Omnibees__c;
                    listaHoteisAtualizar.add(hotelNovo);
                }
            }
        }
        return listaHoteisAtualizar;
    }

    private static String obterEmailHotel(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent) {
        String emailHotel ='';
        if(temEmail(hotelDescriptiveContent)){
            emailHotel = hotelDescriptiveContent.HotelInfo.OwnershipManagementInfosType.OwnershipManagementInfo[0].Emails[0];
        }
        return emailHotel;
    }

    private static Boolean temGuestRooms(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent){
        Boolean temGuestRooms = true;
        if(hotelDescriptiveContent.FacilityInfo==null){
            temGuestRooms = false;
        }else if(hotelDescriptiveContent.FacilityInfo.GuestRoomsType==null){
            temGuestRooms = false;
        }else if(hotelDescriptiveContent.FacilityInfo.GuestRoomsType.GuestRooms==null){
            temGuestRooms = false;
        }
        return temGuestRooms;
    }

    private static Boolean temEmail(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent){
        Boolean temEmail = true;
        if(hotelDescriptiveContent.HotelInfo==null){
            temEmail = false;
        }else if(hotelDescriptiveContent.HotelInfo.OwnershipManagementInfosType==null){
            temEmail = false;
        }else if(hotelDescriptiveContent.HotelInfo.OwnershipManagementInfosType.OwnershipManagementInfo[0]==null){
            temEmail = false;
        }else if(hotelDescriptiveContent.HotelInfo.OwnershipManagementInfosType.OwnershipManagementInfo[0].Emails[0]==null){
            temEmail = false;
        }
        return temEmail;
    }

    private static Boolean temRoomAmenities(DescricaoDeHoteisOmnibeesCallout.GuestRooms quartoOmnibees){
        Boolean temQuartoOmnibees = true;
        if(quartoOmnibees.AmenitiesType==null){
            temQuartoOmnibees = false;
        }else if(quartoOmnibees.AmenitiesType.RoomAmenities==null){
            temQuartoOmnibees = false;
        }
        return temQuartoOmnibees;
    }

    private static String obterAmenidades(DescricaoDeHoteisOmnibeesCallout.HotelDescriptiveContents hotelDescriptiveContent) {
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
}