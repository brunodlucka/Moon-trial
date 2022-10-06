/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 21/09/2022
* Objetivo.: Verificar permissão de acesso e chamar bath inicial (estados)
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
*/ 
public class ExecutarBatchSincronizacaoAdmHotel {
        
    public ExecutarBatchSincronizacaoAdmHotel(ApexPages.StandardSetController controller) {   
    }         
    
    public static void  executaBatch() {
    	//Integer parametroQtdeRegistrosProcessarPorBatchEstados = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates();
		Id IdBatchEstados;
        
        IF(!FeatureManagement.checkPermission('Administracao_Hotelaria_Sincronizacao')){return;}
    	
        AsyncApexJob[] jobs = [select id from AsyncApexJob where status='Processing' AND ApexClass.Name IN ('BatchInternationalStates','BatchInternationalHotels') AND JobType='BatchApex'];

        if (jobs==null || jobs.size()==0) {
            BatchInternationalStates batchEstados = new BatchInternationalStates();
            //IdBatchEstados = Database.executeBatch(batchEstados, parametroQtdeRegistrosProcessarPorBatchEstados);
            IdBatchEstados = Database.executeBatch(batchEstados, 4);
        }
    }
}