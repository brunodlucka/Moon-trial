/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 19/09/2022
* Objetivo.: Script só para criar um job agendado para executar a sincronização de hotelaria
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
public class BatchInternationalStatesSchedule {

    public static void executar(){
		String jobId;        
    	//                    seg min hor dia mes weekday ano
        String cronExpressao = '0 0 1 ? * SUN';
        if(Test.isRunningTest()){
        	jobId = System.schedule('Sincronização Hotéis - Teste', cronExpressao, new BatchInternationalStates());
        }else{
        	jobId = System.schedule('Sincronização Hotéis', cronExpressao, new BatchInternationalStates());                        
        }
        System.debug('jobId:'+ jobId);
    }
    
}