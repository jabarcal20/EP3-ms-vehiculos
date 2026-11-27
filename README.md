# EP3-ms-vehiculos

## Convención de Commits

- Durante el desarrollo del proyecto se utilizó parcialmente una convención formal como Conventional Commits.

## Ramas y Flujo de Trabajo

- Utilizamos Trunk-Based Development, trabajando principalmente sobre la rama `main`.

## Integración Continua y Revisión

- **GitHub Actions:** Cada vez que hacemos `git push`, se activa automáticamente el pipeline de CI para verificar que el proyecto siga compilando.
- **Revisión de cambios:** Antes de dar por terminado un ajuste, revisamos que el microservicio se levante correctamente en ip-publica:9004/swagger-ui/index.html


## Integración de herramientas en el pipeline CI/CD y toma de decisiones técnicas

El flujo de entrega de `ms-vehiculos` se automatizó mediante GitHub Actions en dos etapas secuenciales. En la primera, cada `push` a `main` dispara la compilación con Maven en Java 21, la ejecución de pruebas unitarias sobre H2 en memoria para calcular cobertura y el análisis de seguridad con Snyk tanto en el `pom.xml` como en la imagen Docker; solo si todo aprueba, se publica la imagen en Docker Hub. En la segunda etapa, el pipeline actualiza el servicio en Amazon ECS Fargate, valida que el contenedor responda por HTTP y envía las métricas de cobertura y tiempo de despliegue a CloudWatch. Paralelamente, los registros en ejecución se centralizan en CloudWatch Logs, donde un filtro de errores dispara alertas por correo vía SNS y alimenta un dashboard junto al consumo de CPU y memoria.

Esta visibilidad permite tomar decisiones técnicas respaldadas por datos en todo el ciclo de vida. Antes de liberar, los reportes de Snyk y Maven indican exactamente qué dependencias parchear o qué módulos requieren mayor cobertura de pruebas. Ya en producción, el monitoreo continuo en CloudWatch guía la operación: un aumento en los tiempos de despliegue sugiere optimizar las capas del `Dockerfile`, un uso sostenido de CPU o memoria sobre el 80 % justifica escalar los recursos de la tarea en Fargate, y una alerta de errores en SNS permite auditar los logs de inmediato o ejecutar un *rollback* hacia una revisión anterior estable.

*Evidencia del microservicio levantado*
![Evidencia del microservicio levantado](./evidencias/ms-vehiculos-up.png)

*Evidencia de la correcta conexión a la base de datos RDS*
![Evidencia del correcto funcionamiento de la base de datos RDS](./evidencias/ms-vehiculos-database-up.png)

## Demostración de detención del pipeline ante una falla crítica

El pipeline opera bajo un esquema de fallo rápido (*fail-fast*), donde cualquier error crítico retorna un `exit code 1`, detiene el trabajo activo y omite el despliegue en la nube. Esto quedó demostrado al integrar Snyk con umbral en severidad alta (`--severity-threshold=high`): durante el análisis estático, la herramienta detectó vulnerabilidades críticas de deserialización en `jackson-databind` (`3.1.7` y `2.21.7`) y fallos altos en módulos de Spring Framework (`7.0.9`).

Ante este riesgo, Snyk abortó de inmediato el primer trabajo antes de que se ejecutara el `push` hacia Docker Hub y dejó el segundo trabajo de despliegue en AWS en estado *Skipped*, impidiendo que una imagen vulnerable llegara a producción. El flujo solo logró completarse en verde tras actualizar Spring Boot a `4.0.10`, `springdoc-openapi` a `3.2.1` y fijar `jackson-bom` en `3.1.8` dentro del `pom.xml`, eliminando por completo las rutas vulnerables.

*Evidencia de bloqueo en Snyk*
![Evidencia de bloqueo en Snyk](./evidencias/falla-snyk.png)


## Declaración de asistencia

- Se utilizaron las clases grabadas como paso a paso de apoyo.

- Se utilizaron herramientas de IA como soporte tecnico para la lectura y resolucion de errores en configuraciones de Maven y la estructuracion de la documentación del proyecto.

## Conclusión y reflexión individual

### Justificacion de las decisiones

- **Amazon ECS/Cluster**: se utilizó amazon ECS / Cluster como infraestructura de contenedores porque es el metodo que utilizamos en clase como preferencia.

- **AWS CloudWatch**: se utilizó aws cloudwatch para visualizar logs del microservicio porque fue la herramienta vista en clases.

*Evidencia de AWS CloudWatch*
![Evidencia widget de AWS Cloudwatch](./evidencias/aws-cloudwatch.png)

- **Snyk**: se utilizó snyk para implementar politicas de cumplimiento porque fué la herramienta que se utilizó en el curso.

- **SonarQube**: otra herramienta para implementar politicas de cumplimiento vista en el curso, se descartó esta opción porque el token venció y no se nos permitió crear otro.

### Reflexión individual

- **Jorge Abarca Lagos**: personalmente lo que más me complicó fué leer y entender los errores por falta de experiencia/conocimientos, el apoyo de IA fue principalmente por este motivo, lo demas fue seguir el paso a paso visto en clases y adaptarlo al microservicio trabajado, un ejemplo de esto es que en la configuración de cluster vista en clases se configuró la parte de cliente/servidor ya que los 3 microservicios (2 de backend y 1 frontend) estaban conectados, y en ms-vehiculos no fué necesario.
