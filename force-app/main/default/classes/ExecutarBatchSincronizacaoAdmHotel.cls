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

    public static final String ADM_HOTELARIA_SINCRONIZACAO = 'Administracao_Hotelaria_Sincronizacao';

    public ExecutarBatchSincronizacaoAdmHotel(ApexPages.StandardSetController controller) {}

    public Boolean getTemPermissao() {
        return FeatureManagement.checkPermission(ADM_HOTELARIA_SINCRONIZACAO);
    }

    public static void executaBatchOmnibees() {
        //Integer parametroQtdeRegistrosProcessarPorBatchEstados = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates();
        Id idBatchEstados;

        if(!FeatureManagement.checkPermission(ADM_HOTELARIA_SINCRONIZACAO)){return;}

        List<AsyncApexJob> jobs = obterTrabalhosDoApexEmExecucao();

        if (jobs == null || jobs.isEmpty()) {
            BatchInternationalStates batchEstados = new BatchInternationalStates();
            //idBatchEstados = Database.executeBatch(batchEstados, parametroQtdeRegistrosProcessarPorBatchEstados);
            idBatchEstados = Database.executeBatch(batchEstados, 4);
        }
    }

    public static void executaBatchSAP() {
        //Integer parametroQtdeRegistrosProcessarPorBatchEstados = ConfiguracaoEmpresaUtils.obterBatchSizeInternationalStates();
        Id idBatchHoteisSAP;

        if(!FeatureManagement.checkPermission(ADM_HOTELARIA_SINCRONIZACAO)){return;}

        List<AsyncApexJob> jobs = obterTrabalhosDoApexEmExecucao();

        if(jobs == null || jobs.isEmpty()) {
            BatchSincronizacaoHoteisSAP batchHoteisSAP = new BatchSincronizacaoHoteisSAP();
            idBatchHoteisSAP = Database.executeBatch(batchHoteisSAP, 50);
        }
    }

    private static List<AsyncApexJob> obterTrabalhosDoApexEmExecucao() {
        return [SELECT Id FROM AsyncApexJob WHERE status='Processing' AND ApexClass.Name IN ('BatchInternationalStates','BatchInternationalHotels','BatchSincronizacaoHoteisSAP') AND JobType='BatchApex'];
    }

}