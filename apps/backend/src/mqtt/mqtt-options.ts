import { readFileSync } from 'fs';
import { MqttOptions, Transport } from '@nestjs/microservices';

// AWS IoT Core requires X.509 client certs and a unique clientId per connection.
// Without MQTT_CA_FILE/MQTT_CERT_FILE/MQTT_KEY_FILE we fall back to a plain
// broker, which keeps the local docker-compose Mosquitto setup working.
function buildMqttOptions(): MqttOptions {
  const options: MqttOptions['options'] = {
    url: process.env.MQTT_BROKER ?? 'mqtt://localhost:1883',
  };

  const ca = process.env.MQTT_CA_FILE;
  const cert = process.env.MQTT_CERT_FILE;
  const key = process.env.MQTT_KEY_FILE;

  if (ca && cert && key) {
    options.ca = readFileSync(ca);
    options.cert = readFileSync(cert);
    options.key = readFileSync(key);
    options.rejectUnauthorized = true;
  }

  if (process.env.MQTT_CLIENT_ID) {
    options.clientId = process.env.MQTT_CLIENT_ID;
  }

  return { transport: Transport.MQTT, options };
}

export { buildMqttOptions };
