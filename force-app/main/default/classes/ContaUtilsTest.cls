@IsTest
public class ContaUtilsTest {
    @IsTest
    public static void deveObterPrimeiroNomeDaConta () {
        Account conta = new Account(
            Name = 'John F. Doe'
        );

        System.assertEquals('John', ContaUtils.obterPrimeiroNomeDaConta(conta));
    }
}