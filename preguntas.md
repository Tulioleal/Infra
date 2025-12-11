# Respuestas

## ¿Qué información guarda el archivo ```.tfstate```?

El archivo ```.tfstate``` es el registro fundamental de **Terraform** que mapea, en texto plano, la identidad y los atributos de la infraestructura real desplegada en la nube con respecto a tu código, y por seguridad, debe almacenarse en un backend remoto cifrado.

## ¿Por qué es importante usar ```depends_on```?

Usar ```depends_on``` es fundamental para establecer explícitamente una relación de dependencia entre recursos, asegurando que un recurso se **cree**, **modifique** o **destruya** solo después de que su dependencia haya completado su operación.

## ¿Por qué es importante destruir los recursos al finalizar?

Es crucial destruir los recursos al finalizar proyectos para **evitar el gasto fantasma innecesari**o bajo el modelo de pago por uso de la nube, **liberar cuotas de proyecto** y **reducir la superficie de ataque de seguridad**, manteniendo la higiene y salud financiera de la infraestructura.