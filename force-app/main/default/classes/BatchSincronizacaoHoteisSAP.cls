/* -------------------------------------------------------------------------
* Autor....: Benedito Reis Junior - Deloitte
* Data.....: 22/09/2022  
* Objetivo.: Sincronizar os hotéis criados ou atualizados com o SAP
* US 2417125 - API SAP - Sincronização hotel
*  -------------------------------------------------------------------------
*/ 
public without sharing class BatchSincronizacaoHoteisSAP implements Database.Batchable<sObject>, Database.AllowsCallouts{
    
    private Log log;
    public class BatchSincronizacaoHoteisSAPException extends Exception {}    

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        System.debug('Start =====================');
        List<Administracao_Hotelaria__c> listaHoteis = new AdministracaoHotelariaRepository().obterHoteisAtivosAtualizarSAP(); 
        return listaHoteis; 
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> listHoteis) {  
        System.debug('Execute =====================');
        
		AdministracaoHotelariaRepository administracaoHotelariaRepository;
        List<Administracao_Hotelaria__c> listaHoteisAtualizacao = new List<Administracao_Hotelaria__c>(); 
        ClienteSAPCallout servicoBusinessPartners = new ClienteSAPCallout();
                                
        for(Administracao_Hotelaria__c hotel : listHoteis) {
            
            Boolean registroInseridoSAP = hotel.Registro_inserido_SAP__c;
            Administracao_Hotelaria__c registroHotel = hotel;
           
            Boolean retornoServico = false;

            try
            {
                if(registroInseridoSAP)
                {
                    retornoServico = servicoBusinessPartners.atualizarHotel(hotel);
                }else
                {
                    retornoServico = servicoBusinessPartners.cadastrarHotel(hotel);
                }
                if(retornoServico)
                {
                    registroHotel.Pendente_sincronizacao_SAP__c = false;
                    registroHotel.Registro_inserido_SAP__c = true;
                    listaHoteisAtualizacao.add(registroHotel);
                }else
                {
                    System.debug('O Serviço SAP (Business Partners) está indisponível.');
                }
            }
            catch (Exception ex)
            {
                new Log().excecao(ex);
                System.debug('ex.getMessage() '+ex.getMessage());
                throw new BatchSincronizacaoHoteisSAPException('Não foi possível inserir/atualizar os hotéis.', ex);
            }
	   	}
        if(!listaHoteisAtualizacao.isEmpty()){
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoHotel(listaHoteisAtualizacao);

            } catch (Exception ex) {
                new Log().excecao(ex);
                throw new BatchSincronizacaoHoteisSAPException('Não foi possível inserir/atualizar os hotéis.', ex);
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finish =====================');
    }
}