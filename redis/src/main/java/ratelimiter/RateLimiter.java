package ratelimiter;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.time.Instant;
import java.util.Map;

import redis.clients.jedis.Jedis;
import redis.clients.jedis.JedisPool;

public class RateLimiter {

  private final Jedis redis;
  private final String label;
  private final long maxRequestCount;
  private final long timeWindowSeconds;

  public RateLimiter(Jedis redis, String label, long maxRequestCount, long timeWindowSeconds) {
    this.redis = redis;
    this.label = label;
    this.maxRequestCount = maxRequestCount;
    this.timeWindowSeconds = timeWindowSeconds;
  }

  public boolean pass() {
    long currentTimeMillis = System.currentTimeMillis();
    long windowDurationMillis = timeWindowSeconds * 1000;

    // Знаение у field должно представлять собой currentTimeMillis
    // Если fieldTime + windowDurationMillis > currentTimeMillis, значит время еще есть и запись не протухла (учитываем)
    // Если fieldTime + windowDurationMillis <= currentTimeMillis, значит запись протухла (не учитываем при счете) и можем удалять
    Map<String, String> allFields = redis.hgetAll(label);

    int requestCounterByLabel = 0;
    for (Map.Entry<String, String> entry : allFields.entrySet()) {
      long fieldTime = Long.parseLong(entry.getKey());

      if (fieldTime + windowDurationMillis > currentTimeMillis){
        requestCounterByLabel += Integer.parseInt(entry.getValue());
      }else {
        redis.hdel(label, entry.getKey());
      }
    }

    boolean isAllowed = requestCounterByLabel < maxRequestCount;
    if (isAllowed){
      redis.hincrBy(label, Long.toString(currentTimeMillis), 1);
    }

    return isAllowed;
  }

  public static void main(String[] args) {
    JedisPool pool = new JedisPool("localhost", 6379);

    try (Jedis redis = pool.getResource()) {
      RateLimiter rateLimiter = new RateLimiter(redis, "pr_rate", 1, 1);

      BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
      long prev = Instant.now().toEpochMilli();
      long now;

      while (true) {
        try {
          String s = br.readLine();
          if (s == null || s.equals("q")) {
            return;
          }
          boolean passed = rateLimiter.pass();

          now = Instant.now().toEpochMilli();
          if (passed) {
            System.out.printf("%d ms: %s", now - prev, "passed");
            prev = now;
          } else {
            System.out.printf("%d ms: %s", now - prev, "limited");
          }
        } catch (IOException e) {
          e.printStackTrace();
        }
      }

    }
  }
}
