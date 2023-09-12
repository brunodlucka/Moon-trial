public abstract class FaturaCanceladaUseCaseAbstract {

    public abstract void execute(Data data);

    public class Data {
        public Bill bill;

        public Boolean isPagamentoDeTaxaVerificacao() {
            return !String.isBlank(bill?.id) && !String.isBlank(bill?.code) && String.isBlank(bill?.subscription?.id);
        }

    }

    public class Bill {
        public String id { get; set; }
        public String code { get; set; }
        public Subscription subscription {get; set;}
    }

    public class Subscription {
        public String id { get; set; }
        public String code { get; set; }
    }
    
}