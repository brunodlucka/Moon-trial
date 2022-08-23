public class SObjectRepository extends AbstractRepository {

    public CustomSaveResult getCustomSaveResult(List<Database.SaveResult> saveResult) {
        return new CustomSaveResult(saveResult);
    }

    public class CustomSaveResult {
        public List<String> idsFalha;
        public List<String> idsSucesso;
        private List<Database.SaveResult> saveResult;

     public CustomSaveResult(List<Database.SaveResult> saveResult) {
        this.saveResult = saveResult;
        this.idsFalha = new List<String>();
        this.idsSucesso = new List<String>();
        preencherIdsDeRetorno();
     }

        public void preencherIdsDeRetorno() {
            for (Database.SaveResult sr : this.saveResult) {
                if (sr.isSuccess()) {
                    idsSucesso.add(String.valueOf(sr.getId()));
                } else {
                    for(Database.Error err : sr.getErrors()) {
                        idsFalha.add(String.valueOf(sr.getId()));
                    }
                }
            }
        }
    }
}