public class PricebookRepository extends AbstractRepository {
    
    public Pricebook2 obterPricebookPadrao(){
        return [SELECT Id, IsStandard FROM Pricebook2 WHERE IsStandard = true];
    }

    public Pricebook2 obterPricebookDeRenovacao(){
        return [SELECT Id, IsStandard FROM Pricebook2 WHERE Name = 'Renovação' AND IsActive = true];
    }
}