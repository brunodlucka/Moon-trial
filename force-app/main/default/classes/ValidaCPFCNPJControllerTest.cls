@isTest
public class ValidaCPFCNPJControllerTest {
    
    @isTest
    public static void testeCPFValido(){

        ValidaCPFCNPJController.FlowInput input = new ValidaCPFCNPJController.FlowInput();
        input.documento = '81359448020';
        input.tipoDocumento = 'CPF';

        Test.startTest();
            List<ValidaCPFCNPJController.FlowOutput> outputs = ValidaCPFCNPJController.iniciar(new List<ValidaCPFCNPJController.FlowInput>{input});
        Test.stopTest();

        System.assertEquals(true, outputs[0].documentoValido, 'O CPF deveria ser valido!');
    }

    @isTest
    public static void testeCPFInvalido(){

        ValidaCPFCNPJController.FlowInput input = new ValidaCPFCNPJController.FlowInput();
        input.documento = '82740165819';
        input.tipoDocumento = 'CPF';

        Test.startTest();
            List<ValidaCPFCNPJController.FlowOutput> outputs = ValidaCPFCNPJController.iniciar(new List<ValidaCPFCNPJController.FlowInput>{input});
        Test.stopTest();

        System.assertEquals(false, outputs[0].documentoValido, 'O CPF deveria ser invalido!');
    }

    @isTest
    public static void testeCNPJValido(){

        ValidaCPFCNPJController.FlowInput input = new ValidaCPFCNPJController.FlowInput();
        input.documento = '60674373000170';
        input.tipoDocumento = 'CNPJ';

        Test.startTest();
            List<ValidaCPFCNPJController.FlowOutput> outputs = ValidaCPFCNPJController.iniciar(new List<ValidaCPFCNPJController.FlowInput>{input});
        Test.stopTest();

        System.assertEquals(true, outputs[0].documentoValido, 'O CNPJ deveria ser valido!');
    }

    @isTest
    public static void testeCNPJInvalido(){

        ValidaCPFCNPJController.FlowInput input = new ValidaCPFCNPJController.FlowInput();
        input.documento = '72839265656565';
        input.tipoDocumento = 'CNPJ';

        Test.startTest();
            List<ValidaCPFCNPJController.FlowOutput> outputs = ValidaCPFCNPJController.iniciar(new List<ValidaCPFCNPJController.FlowInput>{input});
        Test.stopTest();

        System.assertEquals(false, outputs[0].documentoValido, 'O CNPJ deveria ser invalido!');
    }
}