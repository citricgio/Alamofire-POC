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

