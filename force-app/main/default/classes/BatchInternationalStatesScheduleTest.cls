/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 19/09/2022
* Objetivo.: Criar um job agendado para executar a sincronização de hotelaria
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
@isTest
public class BatchInternationalStatesScheduleTest {
    
   @isTest static void BatchInternationalScheduleTest()
    {    	
        test.startTest();
        BatchInternationalStatesSchedule.executar();        
        Id jobId = [select Id from AsyncApexJob where JobType = 'ScheduledApex'].Id;
        test.stopTest();
                
        //system.abortJob(jobId);
        system.assert(jobId != null);
    }
}