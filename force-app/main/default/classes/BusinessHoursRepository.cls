public class BusinessHoursRepository {

    public BusinessHours obterPorNome(String nome) {
        List<BusinessHours> bhs = [SELECT Id,
                                            Name
                                    FROM BusinessHours
                                    WHERE Name =: nome];

        if(bhs.size() > 0) {
            return bhs[0];
        }
        return null;
    }
}