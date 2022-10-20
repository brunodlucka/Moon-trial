/* ---------------------------------------------------------------------------
* Autor....: Guilherme Kaiser - Deloitte
* Data.....: 21/09/2022
* Objetivo.: Verificar permissão de acesso e chamar bath inicial (estados)
* OS 2397844 - Omnibees - Sincronização de Cidades e Hotéis Internacionais
*  ---------------------------------------------------------------------------
* Data.....: 26/09/2022
* Objetivo.: incluir chamada para batch sincronização hoteis SALESFORCE e SAP
* OS 2397844 - Omnibees - Sincronização SAP
*  ---------------------------------------------------------------------------
*/ 
public class ExecutarBatchSincronizacaoAdmHotel {
        
    public ExecutarBatchSincronizacaoAdmHotel(ApexPages.StandardSetController controller) {   
    }         
    
    public static void  executaBatchOmnibees() {
    	//Integer parametroQtdeRegistrosProcessarPorBatchEstados = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates();
		Id IdBatchEstados;
        
        IF(!FeatureManagement.checkPermission('Administracao_Hotelaria_Sincronizacao')){return;}
    	
        AsyncApexJob[] jobs = [select id from AsyncApexJob where status='Processing' AND ApexClass.Name IN ('BatchInternationalStates','BatchInternationalHotels','BatchSincronizacaoHoteisSAP') AND JobType='BatchApex'];

        if (jobs==null || jobs.size()==0) {
            BatchInternationalStates batchEstados = new BatchInternationalStates();
            //IdBatchEstados = Database.executeBatch(batchEstados, parametroQtdeRegistrosProcessarPorBatchEstados);
            IdBatchEstados = Database.executeBatch(batchEstados, 4);
        }
    }

    public static void  executaBatchSAP() {
    	//Integer parametroQtdeRegistrosProcessarPorBatchEstados = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates();
		Id IdBatchHoteisSAP;
        
        IF(!FeatureManagement.checkPermission('Administracao_Hotelaria_Sincronizacao')){return;}
    	
        AsyncApexJob[] jobs = [select id from AsyncApexJob where status='Processing' AND ApexClass.Name IN ('BatchInternationalStates','BatchInternationalHotels','BatchSincronizacaoHoteisSAP') AND JobType='BatchApex'];

        if (jobs==null || jobs.size()==0) {
            BatchSincronizacaoHoteisSAP batchHoteisSAP = new BatchSincronizacaoHoteisSAP();
            IdBatchHoteisSAP = Database.executeBatch(batchHoteisSAP, 50);
        }
    }    
    
}