package mqtt

import (
	"crypto/tls"
	"crypto/x509"
	"encoding/json"
	"fmt"
	"os"

	mqtt "github.com/eclipse/paho.mqtt.golang"
)

type Publisher struct {
	client mqtt.Client
	topic  string
}

// Options carries everything the publisher needs. CAFile/CertFile/KeyFile are
// only set when talking to AWS IoT Core, which requires X.509 client certs.
// Leaving them empty keeps the plain Mosquitto setup working.
type Options struct {
	Broker   string
	RadioID  string
	CAFile   string
	CertFile string
	KeyFile  string
}

func newTLSConfig(caFile, certFile, keyFile string) (*tls.Config, error) {
	ca, err := os.ReadFile(caFile)
	if err != nil {
		return nil, fmt.Errorf("read CA %s: %w", caFile, err)
	}

	pool := x509.NewCertPool()
	if !pool.AppendCertsFromPEM(ca) {
		return nil, fmt.Errorf("no certificates parsed from %s", caFile)
	}

	cert, err := tls.LoadX509KeyPair(certFile, keyFile)
	if err != nil {
		return nil, fmt.Errorf("load key pair: %w", err)
	}

	return &tls.Config{RootCAs: pool, Certificates: []tls.Certificate{cert}}, nil
}

func NewPublisher(opts Options) *Publisher {
	options := mqtt.NewClientOptions().
		AddBroker(opts.Broker).
		SetClientID(opts.RadioID).
		SetAutoReconnect(true).
		SetOnConnectHandler(func(c mqtt.Client) {
			fmt.Println("MQTT connected")
		}).
		SetConnectionLostHandler(func(c mqtt.Client, err error) {
			fmt.Println("MQTT connection lost:", err)
		})

	if opts.CAFile != "" && opts.CertFile != "" && opts.KeyFile != "" {
		tlsConfig, err := newTLSConfig(opts.CAFile, opts.CertFile, opts.KeyFile)
		if err != nil {
			panic(err)
		}
		options.SetTLSConfig(tlsConfig)
	}

	client := mqtt.NewClient(options)
	if token := client.Connect(); token.Wait() && token.Error() != nil {
		panic(token.Error())
	}

	topic := fmt.Sprintf("firetrucks/%s/crew", opts.RadioID)
	return &Publisher{client: client, topic: topic}
}

func (publisher *Publisher) PublishCrew(crew []string) {
	if crew == nil {
		crew = []string{}
	}
	payload, _ := json.Marshal(map[string][]string{"crew": crew})
	publisher.client.Publish(publisher.topic, 1, false, payload).Wait()
	fmt.Printf("Published crew (%d): %s\n", len(crew), payload)
}

func (publisher *Publisher) Close() {
	publisher.client.Disconnect(250)
}
