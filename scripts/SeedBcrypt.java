import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

class SeedBcrypt {
    public static void main(String[] args) throws Exception {
        var reader = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        var password = reader.readLine();
        if (password == null || password.length() < 8 || password.length() > 16) {
            throw new IllegalArgumentException("Use a local password between 8 and 16 characters.");
        }
        System.out.println(new BCryptPasswordEncoder(12).encode(password));
    }
}
