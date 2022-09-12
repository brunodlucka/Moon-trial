public abstract inherited sharing class AbstractRepository {

    public virtual  object cadastrar(List<SObject> Objs) {
        if(Objs?.isEmpty())
            //throw new GenericException('Você está tentando inserir uma lista de sObjects vazia!');

        insert Objs;
        return Objs;
    }

    public virtual  object cadastrar(SObject Obj) {
        insert obj;
        return obj;
    }

    public virtual object atualizar(SObject Obj) {
        update obj;
        return obj;
    }

    public virtual void atualizar(List<SObject> Objs) {
        update objs;
    }

    public virtual List<Database.SaveResult> atualizar(List<SObject> Objs, Boolean allOrNone) {
        return Database.Update(objs,allOrNone);
    }

    public virtual void cadastrarAtualizar(List<SObject> objs) {
        upsert objs;
    }

    public virtual void excluir(List<SObject> objs) {
        delete objs;
    }

    public virtual void excluir(SObject obj) {
        delete obj;
    }
}
