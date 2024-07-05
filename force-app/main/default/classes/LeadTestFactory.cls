/**
 * Classe fábrica de objetos de teste de Lead. 
 * Autor: Leonardo Barão
 * Data: 21/05/2024
 */
@isTest
public without sharing class LeadTestFactory {
    public static Lead criar(Boolean persistir) {
        Lead lead = new Lead(
            LastName = 'Mock LastName',
            Company = 'Mock Company'
        );

        if (persistir) { insert lead; }

        return lead;
    }

    public static Lead obterPrimeiro() {
        return [SELECT 
                    Id, 
                    LastName,
                    OwnerId,
                    Status
                FROM Lead 
                LIMIT 1];
    }
}