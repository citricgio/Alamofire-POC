## [EN]

## Context

This PoC was created to investigate a bug in the DebugSwift repository where HTTP requests made through the Alamofire networking library would fail whenever a client certificate was used. However, the same requests succeeded when DebugSwift was disabled.

This happens because DebugSwift uses its own URLSession, which does not receive the credentials configured within Alamofire. When the server requests a client certificate, no certificate is provided, causing the request to fail with an HTTP 403 response and an empty payload. When DebugSwift is disabled, Alamofire handles the authentication challenge itself, allowing the request to succeed.

## Conclusions

There is no clean way to forward credentials between the two URLSession instances because the credentials are managed internally by Alamofire and are not accessible to DebugSwift. The only way it works without additional handling is to prevent DebugSwift from intercepting the request, but in that case the request would not appear in the application's logs.

Using the URLSessionDelegateRegistry, which is already available in the DebugSwift repository, solves the problem by forwarding the client certificate stored within the application whenever the server requests it. However, the developer must implement a delegate that provides the certificate to DebugSwift and maintain a strong reference to that delegate.

As an alternative, I created authenticationChallengeHandler, which provides the same functionality as the delegate-based solution but through a closure. This removes the need to create a dedicated delegate, making the implementation simpler and more straightforward.

## [PT-BR]
## Contexto
Esta POC serve para entender um bug no repo DebugSwift que fazia com que chamadas feitas pela biblioteca de rede Alamofire, quando feitas junto com um certificado do cliente, davam erro HTTP, mas quando desabilitava o DebugSwift, as requisições davam sucesso. 

Isso acontece pois o DebugSwift usa uma URLSession própria, que não recebe a credencial configurada no Alamofire. Quando o servidor pede o certificado do cliente, nada é enviado e a requisição falha com 403 e dados vazios. Com o DebugSwift desabilitado, o próprio Alamofire responde ao pedido, por isso a requisição tem sucesso.

## Conclusões
Não existe uma forma limpa de repassar as credenciais entre as URLSessions porque elas ficam dentro do Alamofire, e o DebugSwift não tem acesso a ela. Só funciona se o DebugSwift não interceptar o request, mas ela não apareceria nos logs do app.

O uso de URLSessionDelegateRegistry, já presente no repositório do DebugSwift, resolve o problema repassando o certificado que fica dentro do app quando o servidor solicita, mas o desenvolvedor precisa implementar um delegate que entregue o certificado ao DebugSwift e manter uma referência forte a ele.

Como alternativa, criei o authenticationChallengeHandler, que faz o mesmo que o delegate faria, mas com uma closure, sem necessidade de criar um delegate, por isso ele facilita a implementação. 

## Demonstração

OBS: Nesse exemplo, os três cenários fazem a mesma requisição Alamofire no método run() e todos são interceptados pelo debugSwift

https://github.com/user-attachments/assets/5fcf7818-3999-46cd-908e-5f78c5c94b8a

