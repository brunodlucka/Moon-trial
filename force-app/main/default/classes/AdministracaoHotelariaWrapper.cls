public class AdministracaoHotelariaWrapper {

    private Administracao_Hotelaria__c admHotelaria;
    private Boolean bloquearHotel;

        public AdministracaoHotelariaWrapper(Administracao_Hotelaria__c admHotelaria) {
            this.admHotelaria = admHotelaria;
        }

        public AdministracaoHotelariaWrapper(Administracao_Hotelaria__c admHotelaria, Boolean bloquearHotel) {
            this.admHotelaria = admHotelaria;
            this.bloquearHotel = bloquearHotel;
        }

        public Boolean obterHotelBloqueado() {
            return this.bloquearHotel;
        }

        public String obterNomeDoHotel() {
            return this.admHotelaria.Hotel_Omnibees__c;
        }

        public String obterCidadeDoHotel() {
            return this.admHotelaria.Localizacao__r.Cidade_Omnibees__c;
        }

        public String obterEstadoDoHotel() {
            return this.admHotelaria.Localizacao__r?.Sigla_do_estado_Omnibees__c;
        }

        public String obterPaisDoHotel() {
            return this.admHotelaria.Localizacao__r.Pais_Omnibees__c;
        }

        public String obterDescricaoDoHotel() {
            return this.admHotelaria.Descricao_do_hotel_Omnibees__c;
        }

        public String obterCodigoDoHotel() {
            return this.admHotelaria.Id_do_hotel_Omnibees__c;
        }
    
    	public List<HotelAmenity> obterAmenidadesHotel() {
            System.debug('valor do campo amenidades ->' + this.admHotelaria.Amenidades__c);
            System.debug('valor em String da String ->' + (String)this.admHotelaria.Amenidades__c);
            if(this.admHotelaria == null || this.admHotelaria.Amenidades__c == null) 
                return new List<HotelAmenity>();
            
            String plainTexto = this.admHotelaria.Amenidades__c.stripHtmlTags();
            System.debug('Valor tentado - > ' + plainTexto);
            Amenities amenidades = (Amenities) JSON.deserialize(plainTexto, Amenities.class);
            System.debug(amenidades);
        	return amenidades.HotelAmenities;
    	}
    	
    	public List<RoomAmenity> obterAmenidadesQuarto() {
            if(this.admHotelaria == null || this.admHotelaria.Amenidades__c == null) 
                return new List<RoomAmenity>();
            String plainTexto = this.admHotelaria.Amenidades__c.stripHtmlTags();
            Amenities amenidades = (Amenities) JSON.deserialize(plainTexto, Amenities.class);
        	return amenidades.RoomAmenities;
    	}
    
    	public class Amenities {
            @AuraEnabled
        	public List<HotelAmenity> HotelAmenities { get; set; }
            @AuraEnabled
        	public List<RoomAmenity> RoomAmenities { get; set; }
    	}
    
    	public class HotelAmenity {
            @AuraEnabled
	        public String Code { get; set; }
            @AuraEnabled
    	    public String HotelAmenity { get; set; }
    	}

    	public class RoomAmenity {
            @AuraEnabled
        	public String RoomAmenity { get; set; }
            @AuraEnabled
        	public String Code { get; set; }
    	}
}