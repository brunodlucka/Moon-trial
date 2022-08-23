public class UUID {
    public static String generate () {
        String randomBytesHex = EncodingUtil.ConvertTohex(Crypto.GenerateAESKey(128));

        return randomBytesHex.substring(0, 8)
            + '-' + randomBytesHex.substring(8, 12)
            + '-' + randomBytesHex.substring(12, 16)
            + '-' + randomBytesHex.substring(16, 20)
            + '-' + randomBytesHex.substring(20);
    }
}