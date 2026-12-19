# Patrones de diseño aplicados a un flujo de pedidos

Un patrón de diseño no es una pieza para exhibir: es una forma de aislar una variación o una dependencia cuando el código ya la justifica. En el flujo de pedidos de [`lab-api-local-azure`](https://github.com/lanuzalorenzo/lab-api-local-azure) he usado cuatro en problemas concretos y he dejado fuera los que solo habrían añadido indirección.

El recorrido es el de un `OrderCreatedV1`: el pedido se crea, se guarda con un mensaje de outbox, se publica y se consume sin repetir efectos. Los ejemplos son código propio, con sus pruebas xUnit en el mismo repositorio; la suite de `EcommerceApi.sln` pasó en local el 2026-12-19. Las pruebas contra el emulador de Service Bus viven fuera de esa suite y no se presentan como ejecutadas.

## Strategy en las reglas de validación

**Problema.** El consumidor valida cabecera, identificador del mensaje, líneas y total. Son bloques independientes y el rechazo debe informar de todos sus errores, no solo del primero.

**Aplicación.** `IOrderMessageRule` expone `Validate(OrderCreatedV1, string)` y devuelve cada error como una cadena. Cuatro reglas concretas implementan la interfaz; el handler las recibe por inyección, las ejecuta todas y agrupa los resultados:

```csharp
public interface IOrderMessageRule
{
    IEnumerable<string> Validate(OrderCreatedV1 message, string brokerMessageId);
}

// En ProcessOrderHandler:
var validationErrors = _rules
    .SelectMany(rule => rule.Validate(message, messageId))
    .ToList();
```

**Prueba.** `OrderMessageRulesTests` cubre cada regla por separado y `ProcessOrderHandlerTests.HandleAsync_WithSeveralInvalidFields_ReportsEveryError` comprueba que los errores se acumulan.

**Cuándo no usarlo.** Una validación de dos condiciones, o un flujo que debe cortar en el primer fallo, se lee mejor con código directo. Si las reglas dependen del orden, no son estrategias independientes.

## Repository en la idempotencia

**Problema.** El handler necesita saber si un `messageId` ya se procesó sin depender de SQLite ni de su esquema.

**Aplicación.** `IProcessedMessageStore` vive en `Application`; `SqliteProcessedMessageStore` implementa el puerto en `Infrastructure`. Las pruebas unitarias usan un doble en memoria y las de infraestructura ejecutan el repositorio contra SQLite.

**Prueba.** `ProcessOrderHandlerTests.HandleAsync_WithDuplicatedMessage_DoesNotRepeatEffects` y `SqliteOutboxTests.ProcessedMessageStore_IsIdempotent`.

**Cuándo no usarlo.** Un acceso trivial sin variación ni necesidad de prueba aislada no merece interfaz. El repositorio genérico suele esconder operaciones con significado.

## Adapter entre el transporte y el caso de uso

**Problema.** El caso de uso no debe conocer Service Bus, pero el sistema necesita publicar y consumir sus mensajes.

**Aplicación.** `ProcessOrderFunction` adapta el trigger al `IProcessOrderHandler`. En la salida, `IEventPublisher` separa el outbox de sus destinos: `LoggingEventPublisher` para el registro local y `ServiceBusEventPublisher` para Azure Service Bus.

**Prueba.** `PublisherCompositionTests`, en `tests/EcommerceApi.Emulator.Tests` fuera de `EcommerceApi.sln`, comprueba la composición de cada modo y el envío contra el emulador. Esa suite requiere levantar el emulador y no se ejecutó en la verificación local; el broker real de Azure queda fuera de la suite normal y no se presenta como probado.

**Cuándo no usarlo.** Con una sola implementación que no va a cambiar, el adaptador puede ser una capa vacía. Tampoco debe absorber reglas de negocio.

## Mapper explícito entre dominio y contrato

**Problema.** El evento de dominio no debe depender del contrato de integración ni de su versión.

**Aplicación.** `OrderCreatedMapping` convierte `OrderPlacedDomainEvent` en `OrderCreatedV1`, con el identificador de mensaje, las líneas y el total ya traducidos.

**Prueba.** `CreateOrderHandlerTests.HandleAsync_WritesTheOutboxMessageInTheSameTransaction` deserializa el payload y comprueba los campos del contrato.

**Cuándo no usarlo.** Copiar dos objetos sin transformación ni frontera de versión no pide un mapper: duplica código.

## Lo que no compensa aquí

- **Chain of Responsibility:** la validación necesita acumular errores; una cadena que corta al primer fallo perdería ese contrato.
- **CQRS, Mediator, bus interno y factorías:** el flujo ya separa escritura, lectura y entrega con handlers explícitos y outbox. Añadirlos ahora sería complejidad sin problema que la pague.
- **Facade:** no hay varios subsistemas que ocultar; `IProcessOrderHandler` ya es una frontera clara.

Los nombres y conceptos siguen la referencia de [Refactoring Guru](https://refactoring.guru/es/design-patterns); los ejemplos, el código y las pruebas son propios.
