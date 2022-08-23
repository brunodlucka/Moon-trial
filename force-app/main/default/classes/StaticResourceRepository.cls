public class StaticResourceRepository {
    public StaticResource obterPeloNome (String nome) {
        return [SELECT Id, Body FROM StaticResource WHERE Name = :nome];
    }
}