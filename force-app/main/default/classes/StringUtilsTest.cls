@isTest
public class StringUtilsTest {

    @isTest
    static void removerCaracterEspecialTest(){

        String palavra = 'Ântonio?? D\'Avila';

        Test.startTest();
        palavra = StringUtils.removerCaracterEspecial(palavra.toUpperCase());
        Test.stopTest();
        
        System.assertEquals('ANTONIO DAVILA', palavra);
    }
}