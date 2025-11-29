import time
import json
import random
import paho.mqtt.client as mqtt

# Configuration
BROKER = 'broker.hivemq.com'
PORT = 1883
DEVICE_ID = 'device_001'
TOPIC_FILL = f'segrobin/{DEVICE_ID}/fill_levels'
TOPIC_WEIGHT = f'segrobin/{DEVICE_ID}/weight'

def on_connect(client, userdata, flags, rc):
    print(f"Connected with result code {rc}")

client = mqtt.Client()
client.on_connect = on_connect
client.connect(BROKER, PORT, 60)

try:
    print(f"Starting simulation for device: {DEVICE_ID}")
    print(f"Publishing to topics:\n - {TOPIC_FILL}\n - {TOPIC_WEIGHT}")
    
    while True:
        # Simulate Sensor Data
        # In a real scenario, you would read from GPIO pins here
        payload_fill = {
            "organic": random.randint(0, 100),
            "recyclable": random.randint(0, 100),
            "hazardous": random.randint(0, 100),
            "timestamp": time.time()
        }
        
        payload_weight = {
            "recyclable_weight": round(random.uniform(0.5, 5.0), 2),
            "timestamp": time.time()
        }

        # Publish
        client.publish(TOPIC_FILL, json.dumps(payload_fill))
        print(f"Published to {TOPIC_FILL}: {payload_fill}")
        
        client.publish(TOPIC_WEIGHT, json.dumps(payload_weight))
        print(f"Published to {TOPIC_WEIGHT}: {payload_weight}")

        time.sleep(5)

except KeyboardInterrupt:
    print("Disconnecting...")
    client.disconnect()
