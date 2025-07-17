public class ItemdeResgateRepository extends AbstractRepository{

    public List<Item_de_resgate__c> obterPor(String resgateId) {
        List<Item_de_resgate__c> itens = [SELECT 
                                    Id,
                                    Name,
                                    Resgate__c,
                                    Valor__c, 
                                    Tipo_da_Viagem__c,
                                    Item__c,
                                    Inicio_de_viagem__c,
                                    Final_de_viagem__c,
                                    Descricao__c,
                                    Check_in__c,
                                    Check_out__c
                            FROM Item_de_resgate__c
                            WHERE Resgate__c =: resgateId];
        return itens;
    }

    public List<Item_de_resgate__c> obterPorResgates(List<String> resgatesIds) {
                List<Item_de_resgate__c> itens = [SELECT 
                                    Id,
                                    Name,
                                    Resgate__c,
                                    Valor__c, 
                                    Tipo_da_Viagem__c,
                                    Item__c,
                                    Check_in__c,
                                    Check_out__c,
                                    Inicio_de_viagem__c,
                                    Final_de_viagem__c,
                                    Descricao__c
                            FROM Item_de_resgate__c
                            WHERE Resgate__c IN: resgatesIds];
        return itens;
    }

    public List<Item_de_resgate__c> obterQuartosPor(String resgateId) {
        List<Item_de_resgate__c> itens = [SELECT 
                                                Id,
                                                Name,
                                                Resgate__c,
                                                Nome_do_quarto__c,
                                                Politica_de_cancelamento__c,
                                                Regime_de_alimentacao__c,
                                                Extras_incluidos__c,
                                                Descricao__c,
                                                Descricao_do_quarto__c,
                                                RoomId__c,
                                                Status__c
                                                //QuantidadeDeQuartos__c
                                        FROM Item_de_resgate__c
                                        WHERE Resgate__c =: resgateId 
                                        AND RecordTypeId =: ItemDeResgateTipoDeRegistro.HOTEL_RESERVA_CLUBE_MONTREAL];
        return itens;
    }

    public List<Item_de_resgate__c> obterQuartosVigentesPor(String resgateId) {
        List<Item_de_resgate__c> itens = [SELECT 
                                                Id,
                                                Name,
                                                Resgate__c,
                                                Nome_do_quarto__c,
                                                Politica_de_cancelamento__c,
                                                Regime_de_alimentacao__c,
                                                Extras_incluidos__c,
                                                Descricao__c,
                                                Descricao_do_quarto__c,
                                                RoomId__c,
                                                Status__c
                                                //QuantidadeDeQuartos__c
                                        FROM Item_de_resgate__c
                                        WHERE Resgate__c =: resgateId 
                                        AND RecordTypeId =: ItemDeResgateTipoDeRegistro.HOTEL_RESERVA_CLUBE_MONTREAL
                                        AND Status__c !=: ItemDeResgatePickListsValues.STATUS_CANCELADO];
        return itens;
    }

    public List<Item_de_resgate__c> obterItensDeResgatePorIds(List<String> itemDeResgateIds) {
        return [SELECT 
                    Id,
                    Name,
                    Resgate__c,
                    Resgate__r.Conta__c,
                    Resgate__r.Check_in__c,
                    Resgate__r.Check_out__c,
                    Resgate__r.Numero_da_reserva__c,
                    Resgate__r.Administracao_Hotelaria__r.Id_do_hotel_Omnibees__c,
                    Resgate__r.Status__c,
                    Valor__c, 
                    Tipo_da_Viagem__c,
                    Item__c,
                    Check_in__c,
                    Check_out__c,
                    Inicio_de_viagem__c,
                    Final_de_viagem__c,
                    Descricao__c,
                    IndexNumber__c,
                    Status__c
                FROM Item_de_resgate__c
                WHERE Id IN : itemDeResgateIds];
    }
}