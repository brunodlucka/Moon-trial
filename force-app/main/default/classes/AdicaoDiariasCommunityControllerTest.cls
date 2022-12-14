@isTest
public class AdicaoDiariasCommunityControllerTest {

    @isTest
    static void deveExecutarProcessosDeAdicaoDiariasNoSalesforceComSucessoTest() {
        RestContext.response = new RestResponse();
        AdicaoDiariasCommunityController.useCase = new AdicaoDiariasCommunityUseCaseMock();
        AdicaoDiariasCommunityController.adicionar(new AdicaoDiariasCommunityParametros());
        System.assertEquals(StatusCode.OK, RestContext.response.statusCode);
    }

    @isTest
    static void deveExecutarProcessosDeAdicaoDiariasNoSalesforceComFalhaTest() {
        RestContext.response = new RestResponse();
        AdicaoDiariasCommunityController.adicionar(new AdicaoDiariasCommunityParametros());
        System.assertEquals(StatusCode.INTERNAL_SERVER_ERROR, RestContext.response.statusCode);
    }

    @isTest
    static void deveExecutarProcessosDeAdicaoDiariasViaIntegracaoComSucessoTest() {
        RestContext.response = new RestResponse();
        AdicaoDiariasCommunityController.useCase = new AdicaoDiariasCommunityUseCaseMock();
        
        List<AdicaoDiariasCommunityController.FlowInput> inputs = new List<AdicaoDiariasCommunityController.FlowInput>();
        AdicaoDiariasCommunityController.FlowInput input = new AdicaoDiariasCommunityController.FlowInput();
        input.assinaturaId = '';
        input.contaId = '';
        input.pricebookId = '';
        input.produtoId = '';
        input.quantidadeDiariasContratadas = '';
        inputs.add(input);

        List<AdicaoDiariasCommunityController.FlowOutput> outputs = AdicaoDiariasCommunityController.adicionar(inputs);

        System.assertEquals(false, outputs.get(0).falhou);
    }

    @isTest
    static void deveExecutarProcessosDeAdicaoDiariasViaIntegracaoComFalhaTest() {
        RestContext.response = new RestResponse();
        AdicaoDiariasCommunityController.useCase = new AdicaoDiariasCommunityUseCaseMock();
        
        List<AdicaoDiariasCommunityController.FlowInput> inputs = new List<AdicaoDiariasCommunityController.FlowInput>();

        List<AdicaoDiariasCommunityController.FlowOutput> outputs = AdicaoDiariasCommunityController.adicionar(inputs);

        System.assertEquals(true, outputs.get(0).falhou);
    }

    public class AdicaoDiariasCommunityUseCaseMock implements IAdicaoDiariasCommunityUseCase {
        public void iniciarProcessosPorIntegracao(){}
        public void continuarProcessosSalesforce(){}
    }
}
