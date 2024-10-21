@isTest
global class FaturaVindiCalloutBuilderTest implements HttpCalloutMock {

    private static Integer billIdSeed = 258076228;
    private List<BillExtensionBuilder> billsItems;

    public static void setupMockInitializer() {
        
        Request_Parameters__c request = new Request_Parameters__c();
        request.Name = 'ConsultaFaturaVindi';
        request.Endpoint__c = '/bills';
        request.Content_Type__c = 'Application/json';
        request.Method__c = 'GET';
        request.TimeOut__c = 20000;
        request.Named_Credential__c = 'Vindi';

        insert request;

    }


   public static FaturaVindiCalloutBuilderTest declare() 
   {
    return new FaturaVindiCalloutBuilderTest();
   } 
   public static BillExtensionBuilder declareBillDataBuilder() {
    return new BillExtensionBuilder();
   }
   
   public static CustomerDataBuilder declareCustomerDataBuilder() {
    return new CustomerDataBuilder();
   }

   public static PeriodDataBuilder declarePeriodDataBuilder() {
    return new PeriodDataBuilder();
   }

   private FaturaVindiCalloutBuilderTest() {
        billsItems = new List<BillExtensionBuilder>();
   }

    public HTTPResponse build() {
     HttpResponse res =  new HttpResponse();

    res.setHeader('Content-Type', 'application/json');
    res.setBody(buildResponseBody());
    res.setStatusCode(200);

    return res;

   }

   public FaturaVindiCalloutBuilderTest addBill(BillExtensionBuilder billBuilder) {

    this.billsItems.add(billBuilder);
    return this;
   }

   public FaturaVindiCalloutBuilderTest hasCustomerForAllBills(CustomerDataBuilder customerBuilder) {
    for(BillExtensionBuilder billBuilder : billsItems) {
        billBuilder.hasCustomer(customerBuilder);
     } 
     return this;
   }

   public FaturaVindiCallout.BillResponse buildBillResponse() {
    FaturaVindiCallout.BillResponse callOutReponse = new FaturaVindiCallout.BillResponse();

     callOutReponse.bills = new List<FaturaVindiCallout.BillExtension>();

     for(BillExtensionBuilder billBuilder : billsItems) {
        callOutReponse.bills.add(billBuilder
        .build());
     }

     return callOutReponse;
   }

   public String buildResponseBody() {

     FaturaVindiCallout.BillResponse callOutReponse = buildBillResponse();
     return Json.serialize(callOutReponse);

   }

    public void configureHttpResouceMock() {
        System.debug('MOCK ->>>>>> ' + this);
        Test.setMock(HttpCalloutMock.class, this);
    }

    public void configureHttpResouceMultiMock(StaticResourceCalloutMock mock) {

        MultiHttpCalloutMock multiMock = new MultiHttpCalloutMock();
        multiMock.addRequestMock('callout:Vindi/bills?sort_by=created_at&sort_order=desc&query=customer_id=1283328+AND+status!=paid+AND+status!=canceled&per_page=50', this);
        multiMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054&sort_by=created_at&sort_order=desc', mock);
        multiMock.addRequestMock('callout:Vindi/customers?query=registry_code:40048847054', mock);

        Test.setMock(HttpCalloutMock.class, multiMock);
    }

    global HTTPResponse respond(HTTPRequest req) {
        return build();
    }

    global void isExpected(Assetion assert, String unexpectedErrorMessage) {

        System.assertEquals(true, assert.isExpected(this), unexpectedErrorMessage);

    }

    public class CustomerDataBuilder {
        private Integer customerId;
        private String name;
        private String email;

        // public static CustomerDataBuilder declare() {
        //     return new CustomerDataBuilder();
        // }

        private CustomerDataBuilder() {
            customerId = 1852164;
            name = 'Cliente de Teste';
            email = 'cliente.teste@viagensmontreal.com.br';
        }

        public FaturaVindiCallout.Customer build() {

            FaturaVindiCallout.Customer customer = new FaturaVindiCallout.Customer();

            customer.name = name;
            customer.email = email;
            customer.id = customerId;

            return customer;
        }

        public CustomerDataBuilder hasName(String name){

            this.name = name;
            return this;

        }

        public CustomerDataBuilder hasId(Integer customerId) {

            this.customerId = customerId;
            return this;

        }

        public CustomerDataBuilder hasEmail(String email) {

            this.email = email;
            return this;

        }
    }

    public class BillExtensionBuilder {

        
        public Integer incrementbillSeed() {
            
            billIdSeed += 1;
            
            return billIdSeed;
        }
        
        private Integer billId;
        private String status;
        private Datetime createAt;
        private Datetime updateAt;
        private Datetime dueAt;
        private CustomerDataBuilder customerBuilder;
        private PeriodDataBuilder periodBuilder;
        private List<ChargeDataBuilder> chargeBuilderList;

        private BillExtensionBuilder(){
            this.billId = incrementbillSeed();
            this.status = 'paid';
            this.createAt = DateTime.now();
            this.updateAt = Datetime.now();
            this.dueAt = Datetime.newInstance(
                Date.today().year(), 
                Date.today().month(), 
                Date.today().day(),
                23,
                59,
                59
                );

            chargeBuilderList = new List<ChargeDataBuilder>(); 
        }

        public BillExtensionBuilder hasStatus(String status) {
            this.status = status;
            return changeLastChargeStatus(status);
        }

        public BillExtensionBuilder hasBankDebit(String code, String name) {
            
            ChargeDataBuilder chargeBuilder = new ChargeDataBuilder()
            .hasBankDebit(code, name);

            return ChangePaymentMethod(chargeBuilder);
        }

        public BillExtensionBuilder hasBankSlip(String code, String name) {
            
            ChargeDataBuilder chargeBuilder = new ChargeDataBuilder()
            .hasBankSlip(code, name);

            return ChangePaymentMethod(chargeBuilder);
        }

        public BillExtensionBuilder hasDueAt(Datetime dueAt) {
           this.dueAt = dueAt;

           if(chargeBuilderList.size() > 0) {

            chargeBuilderList.get(chargeBuilderList.size() -1)
            .hasDueAt(dueAt);

           }

           return this;
        }

        public BillExtensionBuilder hasPeriod(PeriodDataBuilder periodBuilder) {
           this.periodBuilder = periodBuilder;

           return this;
        }

        public BillExtensionBuilder changeLastChargeStatus(String status) {

            if(chargeBuilderList.size() == 0) return this; 

            ChargeDataBuilder chargeBuilder = chargeBuilderList.get(chargeBuilderList.size() - 1);
            chargeBuilder.hasStatus(status);

            return this;
        }

        public BillExtensionBuilder ChangePaymentMethod(ChargeDataBuilder newChargeBuilder) {
            
            for (ChargeDataBuilder chargeBuilder : chargeBuilderList) {
                chargeBuilder.cancel();
            }

            chargeBuilderList.add(newChargeBuilder);

            return this;
        }

        public BillExtensionBuilder hasCustomer(CustomerDataBuilder customerBuilder) {

            this.customerBuilder = customerBuilder;
            return this;
        }

        public FaturaVindiCallout.BillExtension build() {

            List<StaticResource> sr = [SELECT Id, Body FROM StaticResource WHERE Name = 'BillExtensionTemplate' LIMIT 1];
            String body = sr.get(0).Body.toString();

            FaturaVindiCallout.BillExtension billExtension =  (FaturaVindiCallout.BillExtension)JSON.deserialize(body, FaturaVindiCallout.BillExtension.class);
            
            billExtension.id =  String.valueOf(billId);
            billExtension.status = status;
            billExtension.created_at = createAt;
            billExtension.due_at = dueAt;


            if(customerBuilder != null) {
                billExtension.customer = customerBuilder.build();
            }

            if(chargeBuilderList.size() > 0) {

                billExtension.charges = buildChargeList();
            }

            if(periodBuilder != null) {

                billExtension.period = periodBuilder.build();
            }

            return billExtension;

        }
        private List<FaturaVindiCallout.Charge> buildChargeList() {
            List<FaturaVindiCallout.Charge> charges = new List<FaturaVindiCallout.Charge>();
            for(ChargeDataBuilder chargeBuild : chargeBuilderList) {

                FaturaVindiCallout.Charge charge = chargeBuild.build();
                charges.add(charge);
            }

            return charges;
        }
    }

    public class ChargeDataBuilder {

        private Integer chargeId;
        private String status;
        private Datetime dueAt;
        private Datetime createAt;
        private Datetime paidAt;
        private String amount; 
        private String paymentMethodId;
        private String paymentMethodName;
        private String paymentMethodPublicName;
        private String paymentMethodType;
        private String paymentMethodCode;

        private ChargeDataBuilder() {
            this.chargeId = 11702432;
            this.status = 'paid';
            this.createAt = Datetime.now();
            this.dueAt = Datetime.newInstance(
                Date.today().year(), 
                Date.today().month(), 
                Date.today().day(),
                23,
                59,
                59
                );
            this.paidAt = Datetime.now().addSeconds(5);

            this.paymentMethodId = '51080';
            this.paymentMethodName = 'Cartão de crédito';
            this.paymentMethodPublicName = 'Cartão de crédito';
            this.paymentMethodType = VindiUtils.PaymentTypeCreditCard;
            this.paymentMethodCode = VindiUtils.CARTAO_CREDITO_CODE;

        }

        public ChargeDataBuilder hasBankDebit(String code, string name) {
            
            this.paymentMethodId = '51081';
            this.paymentMethodName = String.isNotEmpty(name) ? name : 'Débito em Conta';
            this.paymentMethodPublicName = 'Débito em conta';
            this.paymentMethodType = VindiUtils.PaymentTypeBankDebit;
            this.paymentMethodCode = code;
            return this;
        }

        public ChargeDataBuilder hasBankSlip(String code, string name) {
            
            this.paymentMethodId = '51082';
            this.paymentMethodName = String.isNotEmpty(name) ? name : 'Boleto Bancário';
            this.paymentMethodPublicName = 'Boleto Bancário';
            this.paymentMethodType = VindiUtils.PaymentTypeBankSlip;
            this.paymentMethodCode = code;
            return this;
        }

        public ChargeDataBuilder hasDueAt(Datetime dueAt) {
            this.dueAt = dueAt;
            return this;
         }
         
        public ChargeDataBuilder hasStatus(String status) {
            this.status = status;
            return this;
        }

        public ChargeDataBuilder cancel() {
            this.status = 'canceled';
            return this;
        }
        
        public FaturaVindiCallout.Charge build() {
            FaturaVindiCallout.Charge charge = new FaturaVindiCallout.Charge();

            charge.id = String.valueOf(chargeId);
            charge.status = status;
            charge.due_at = dueAt;
            charge.amount = amount;
            charge.payment_method = new FaturaVindiCallout.PaymentMethod();

            charge.payment_method.id = paymentMethodId;
            charge.payment_method.name = paymentMethodName;
            charge.payment_method.public_name = paymentMethodPublicName;
            charge.payment_method.type = paymentMethodType;
            charge.payment_method.code = paymentMethodCode;

            return charge;
        }
    }

    public class PeriodDataBuilder {

        private Integer id;
        private Integer cycle;
        private DateTime billingAt;
        private DateTime startAt;
        private DateTime endAt;

        private PeriodDataBuilder() {
            this.id= 12039517;
            this.cycle= 1;
            this.billingAt= Date.today();
            this.startAt= Date.today();
            this.endAt= ((DateTime)Date.today().addDays(31)).addSeconds(-1);
        }

        public PeriodDataBuilder hasId(Integer id) {
            this.id = id;
            return this;
        }

        public PeriodDataBuilder hasCycle(Integer cycle) {
            this.cycle = cycle;
            return this;
        }

        public PeriodDataBuilder hasBillingAt(DateTime billingAt) {
            this.billingAt = billingAt;
            return this;
        }

        public PeriodDataBuilder hasStartAt(DateTime startAt) {
            this.startAt = startAt;
            return this;
        }

        public PeriodDataBuilder hasEndAt(DateTime endAt) {
            this.endAt = endAt;
            return this;
        }

        public FaturaVindiCallout.Period build() {

            FaturaVindiCallout.Period period = new FaturaVindiCallout.Period();

            period.id = String.valueOf(this.id);
            period.cycle = String.valueOf(this.cycle);
            period.billing_at = this.billingAt;
            period.start_at = this.startAt;
            period.end_at = this.endAt;

            return period;

        }
    }

    global interface Assetion {
        Boolean IsExpected(FaturaVindiCalloutBuilderTest mock);
    }
}