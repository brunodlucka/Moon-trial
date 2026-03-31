/* -------------------------------------------------------------------------
* Autor....: Benedito Reis Junior - Deloitte
* Data.....: 22/09/2022  
* Objetivo.: Sincronizar os hotéis criados ou atualizados com o SAP
* US 2417125 - API SAP - Sincronização hotel
*  -------------------------------------------------------------------------
*/ 
public without sharing class BatchSincronizacaoHoteisSAP implements Database.Batchable<sObject>, Database.AllowsCallouts{
    public class BatchSincronizacaoHoteisSAPException extends Exception {}    

    public List<Administracao_Hotelaria__c> start(Database.BatchableContext bc) {
        System.debug('Start =====================');
        List<Administracao_Hotelaria__c> listaHoteis = new AdministracaoHotelariaRepository().obterHoteisAtivosAtualizarSAP(); 
        return listaHoteis; 
    }

    public void execute(Database.BatchableContext bc, List<Administracao_Hotelaria__c> listHoteis) {  
        System.debug('Execute =====================');

        List<Administracao_Hotelaria__c> listaHoteisAtualizacao = new List<Administracao_Hotelaria__c>(); 
        Log log = new Log();
        TokenSAP tokenSAP = new TokenSAP(log);
        ClienteSAPCallout servicoBusinessPartners = new ClienteSAPCallout(log, tokenSAP);
                                
        for (Administracao_Hotelaria__c hotel : listHoteis) {
            Boolean registroInseridoSAP = hotel.Registro_inserido_SAP__c;
            Administracao_Hotelaria__c registroHotel = hotel;
           
            Boolean retornoServico = false;

            try {
                if (registroInseridoSAP) {
                    continue;
                    //retornoServico = servicoBusinessPartners.atualizarHotel(hotel); Temporário devido a US11315, será revertido em algum momento.
                } else {
                    retornoServico = servicoBusinessPartners.cadastrarHotel(hotel);
                }

                if (retornoServico) {
                    registroHotel.Pendente_sincronizacao_SAP__c = false;
                    registroHotel.Registro_inserido_SAP__c = true;
                    listaHoteisAtualizacao.add(registroHotel);
                }
            } catch (Exception ex) {
                Log__c logException = new Log__c();

                logException.Tipo__c = LogTipo.EXCECAO;
                logException.Dados_Requisicao__c = String.format('Erro no processamento do hotel ID: {0} ({1})', new List<String> { hotel.Id, hotel.Hotel_Omnibees__c});
                logException.Excecao__c = 'Message:' + ex.getMessage() + ' -> Stack:' + ex.getStackTraceString();
                log.add(logException);
            }
	   	}

        log.salvar();

        if (!listaHoteisAtualizacao.isEmpty()) {
            try {
                new administracaoHotelariaRepository().inserirOuAtualizarPorCodigoDoHotel(listaHoteisAtualizacao);
            } catch (Exception ex) {
                new Log().excecao(ex);
            }
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Finish =====================');
    }
}