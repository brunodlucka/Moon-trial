@isTest
public class ControleAdimplenciaVindiUseCaseTest {
    
    private static Integer HORAS_COMPENSACAO_BANCARIA = 48;

    @TestSetup
    public static void criarDados() {
        FaturaVindiCalloutBuilderTest.setupMockInitializer();

        Empresa__c empresa = new Empresa__c();
        empresa.Name = 'ConsultaHorasCompensacaoBancaria';
        empresa.Valor__c = String.valueOf(ControleAdimplenciaVindiUseCaseTest.HORAS_COMPENSACAO_BANCARIA);
        insert empresa;

        Account conta = TestUtils.criarConta(true);
        conta.Id_Vindi__c = '1283328';
        conta.Name = 'Cliente Teste';
        update conta;
    }

    
    @isTest
    public static void clienteDeveSerAdimplenteSeNenhumaFaturaEstiverAberta() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        FaturaVindiCalloutBuilderTest.declare().configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void consultarPeloIdDaContaTest() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        FaturaVindiCalloutBuilderTest.declare().configureHttpResouceMock();

        Test.startTest();
            Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultarPeloIdDaConta(conta.Id);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteSeFaturaSePossuirUmaOuMaisFaturasEmCartaoDeCreditoAbertas() {

        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaEmDebitoEmContaAbertaDentroDoLimiteDeVencimento() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataOndeClienteEstaAdimplente = ((Datetime)Date.today().addDays(2))
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataOndeClienteEstaAdimplente)
            .hasPeriod(FaturaVindiCalloutBuilderTest.declarePeriodDataBuilder())
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }


    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaEmDebitoEmContaAbertaDentroDoPrazoDeCompensacaoBancaria() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataDentroPrazoCompensacao = ((Datetime)Date.today())
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataDentroPrazoCompensacao)
            .hasPeriod(FaturaVindiCalloutBuilderTest.declarePeriodDataBuilder())
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }


    @isTest
    public static void clienteDeveSerInadimplenteSePossuirFaturaEmDebitoEmContaAbertaForadoPrazoDeCompensacaoBancaria() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataForaPrazoCompensacao = ((Datetime)Date.today())
        .addHours(-ControleAdimplenciaVindiUseCaseTest.HORAS_COMPENSACAO_BANCARIA)
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataForaPrazoCompensacao)
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }


    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaAbertaComPrimeiraCobrancaEmBoletoDentroDoLimiteDeVencimento() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataOndeClienteEstaAdimplente = ((Datetime)Date.today().addDays(2))
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankSlip(VindiUtils.BOLETO_CODE, 'Boleto Webservice Bradesco')
            .hasDueAt(dataOndeClienteEstaAdimplente)
            .hasPeriod(FaturaVindiCalloutBuilderTest.declarePeriodDataBuilder())
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void clienteDeveSerAdimplenteSePossuirFaturaAbertaComPrimeiraCobrancaEmBoletoDentroDoPrazoDeCompensacaoBancaria() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataDentroPrazoCompensacao = ((Datetime)Date.today())
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankSlip(VindiUtils.BOLETO_CODE, 'Boleto Webservice Bradesco')
            .hasDueAt(dataDentroPrazoCompensacao)
            .hasPeriod(FaturaVindiCalloutBuilderTest.declarePeriodDataBuilder())
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(true, adimplente, 'Deveria ser adimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteSePossuirFaturaAbertaComPrimeiraCobrancaEmBoletoForadoPrazoDeCompensacaoBancaria() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataForaPrazoCompensacao = ((Datetime)Date.today())
        .addHours(-ControleAdimplenciaVindiUseCaseTest.HORAS_COMPENSACAO_BANCARIA)
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankSlip(VindiUtils.BOLETO_CODE, 'Boleto Webservice Bradesco')
            .hasDueAt(dataForaPrazoCompensacao)
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        )
        .configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();
    
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteMesmoSePossuirReemissaoDeCobrancaEmBoleto() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataForaPrazoCompensacao = ((Datetime)Date.today())
        .addHours(-ControleAdimplenciaVindiUseCaseTest.HORAS_COMPENSACAO_BANCARIA)
        .addDays(-1)
        .addSeconds(-1);

        Datetime dataVencimentoNoFuturo = ((Datetime)Date.today())
        .addDays(2)
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest mock =  FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataForaPrazoCompensacao)
            .hasBankSlip(VindiUtils.BOLETO_CODE, 'Boleto Webservice Bradesco')
            .hasStatus('pending')
            .hasDueAt(dataVencimentoNoFuturo)
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        );

        mock.configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();

        //Para o teste ser veridico eu tenho que assegurar que existe uma cobrança cancelada vencida
        // e uma cobrança em boleto ainda não vencida (Adimplencia na Vindi e inadimplente para a Montreal)
        mock.isExpected(new ChecadorReemissaoEmBoleto(), 'Deveria possuir uma cobrança reemitida em boleto');
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }

    @isTest
    public static void clienteDeveSerInadimplenteMesmoSePossuirReemissaodeFatura() {
        
        Account conta = TestUtils.obterPrimeiraContaEncontrada();

        Datetime dataFimPeriodoAnteriorACriacaoFatura = ((Datetime)Date.today())
        .addMonths(-6)
        .addSeconds(-1);

        Datetime dataVencimentoNoFuturo = ((Datetime)Date.today())
        .addDays(2)
        .addSeconds(-1);

        FaturaVindiCalloutBuilderTest mock =  FaturaVindiCalloutBuilderTest.declare()
        .addBill(
            FaturaVindiCalloutBuilderTest.declareBillDataBuilder() 
            .hasStatus('pending')
            .hasBankDebit(VindiUtils.BRADESCO_CODE, 'Débito em conta Bradesco')
            .hasDueAt(dataFimPeriodoAnteriorACriacaoFatura)
            .hasDueAt(dataVencimentoNoFuturo)
            .hasPeriod(FaturaVindiCalloutBuilderTest.declarePeriodDataBuilder()
            .hasStartAt(dataFimPeriodoAnteriorACriacaoFatura.addDays(-30))
            .hasEndAt(dataFimPeriodoAnteriorACriacaoFatura)
            )
            )
        .hasCustomerForAllBills(
            FaturaVindiCalloutBuilderTest.declareCustomerDataBuilder()
            .hasName(conta.Name)
            .hasId(Integer.valueOf(conta.Id_Vindi__c))
        );

        mock.configureHttpResouceMock();

        Test.startTest();
        Boolean adimplente = new ControleAdimplenciaVindiUseCase().consultar(conta.Id_Vindi__c);
        Test.stopTest();

        //Para o teste ser veridico deve assegurar que existe uma fatura não vencida
        // emitida em um período finalizado (Adimplente na Vindi, mas inadimplente para montreal - Ajuste do financeiro)
        mock.isExpected(new ChecadorFaturaEmitidaEmPeriodoFinalizado(), 'Deve ser fatura emitida em um período no passado');
        System.assertEquals(false, adimplente, 'Deveria ser inadimplente');
    }


    private class ChecadorReemissaoEmBoleto implements FaturaVindiCalloutBuilderTest.Assetion {

        public Boolean IsExpected(FaturaVindiCalloutBuilderTest mock) {

            FaturaVindiCallout.BillResponse responseBody =  mock.buildBillResponse();

            if(responseBody == null) return false;

            if(responseBody.bills == null || responseBody.bills.size() == 0) return false;

            for (FaturaVindiCallout.BillExtension bill : responseBody.bills) {
                
                if(bill.charges == null || bill.charges.size() == 0) return false;

                for (Integer i =0; i < bill.charges.size(); i++) {
                
                    FaturaVindiCallout.Charge charge = bill.charges.get(i);

                    if(
                        charge.payment_method.code == VindiUtils.BOLETO_CODE 
                        && i > 0 
                        && charge.status == 'pending' ) return true;
                }

            }
            return false;
        }
    }

    private class ChecadorFaturaEmitidaEmPeriodoFinalizado implements FaturaVindiCalloutBuilderTest.Assetion {

        public Boolean IsExpected(FaturaVindiCalloutBuilderTest mock) {

            FaturaVindiCallout.BillResponse responseBody =  mock.buildBillResponse();

            if(responseBody == null) return false;

            if(responseBody.bills == null || responseBody.bills.size() == 0) return false;

            for (FaturaVindiCallout.BillExtension bill : responseBody.bills) {
                
                if(bill.period.end_at < bill.created_at) return true;

            }

            return false;
        }
    }
}