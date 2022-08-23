public class PricebookRepository extends AbstractRepository {
    public Pricebook2 obterPricebookPadrao(){
        return [SELECT Id, IsStandard FROM Pricebook2 WHERE IsStandard = true];
    }
}