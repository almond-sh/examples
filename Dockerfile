# The "full" almond image: JupyterLab and the almond kernels, plus the JupyterLab extensions of the
# dev.jupyter* Mill commands of almond (variable inspector, almond-scalafmt, plotly, which renders
# plotly-scala charts, …) and Jupyter AI
FROM almondsh/almond-snapshot:latest@sha256:9ffe7770d14c684443dcfc51b46db12a6b0773a9922f01ae293a25d474daf0b4

USER root
# dot, used by reftree in interactive_computing_article.ipynb
RUN apt-get -y update && \
    apt-get install --no-install-recommends -y graphviz && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
USER $NB_UID

# numpy, pandas and matplotlib are used by scalapy.ipynb, from %%python cells and from Scala via ScalaPy.
RUN pip install --no-cache-dir \
      numpy==2.4.6 \
      pandas==3.1.0 \
      matplotlib==3.11.2

# Spark needs these on Java 17 (see spark.ipynb). Jupyter runs the kernels with java directly,
# which picks up JDK_JAVA_OPTIONS.
ENV JDK_JAVA_OPTIONS="--add-opens=java.base/java.lang=ALL-UNNAMED \
--add-opens=java.base/java.lang.invoke=ALL-UNNAMED \
--add-opens=java.base/java.lang.reflect=ALL-UNNAMED \
--add-opens=java.base/java.io=ALL-UNNAMED \
--add-opens=java.base/java.net=ALL-UNNAMED \
--add-opens=java.base/java.nio=ALL-UNNAMED \
--add-opens=java.base/java.util=ALL-UNNAMED \
--add-opens=java.base/java.util.concurrent=ALL-UNNAMED \
--add-opens=java.base/java.util.concurrent.atomic=ALL-UNNAMED \
--add-opens=java.base/jdk.internal.ref=ALL-UNNAMED \
--add-opens=java.base/sun.nio.ch=ALL-UNNAMED \
--add-opens=java.base/sun.nio.cs=ALL-UNNAMED \
--add-opens=java.base/sun.security.action=ALL-UNNAMED \
--add-opens=java.base/sun.util.calendar=ALL-UNNAMED \
-Djdk.reflect.useDirectMethodHandle=false"

COPY --chown=${NB_UID}:${NB_GID} notebooks/ ${HOME}/
