@IsTest
public class UUIDTest {
    @IsTest
    public static void deveGerarUUIDValido () {
        String uuid = UUID.generate();

        System.assertEquals(36, uuid.length());
    }

    @IsTest
    public static void deveGerarUUIDAleatorio () {
        String uuid1 = UUID.generate();
        String uuid2 = UUID.generate();

        System.assertNotEquals(uuid1, uuid2);
    }
}