FROM tomcat:10.1-jdk21-temurin

RUN rm -rf /usr/local/tomcat/webapps/*

COPY app-source.zip /tmp/app-source.zip
RUN mkdir -p /tmp/app \
    && cd /tmp/app \
    && jar -xf /tmp/app-source.zip \
    && cp -a /tmp/app/build/web/. /usr/local/tomcat/webapps/ROOT/ \
    && javac --release 17 -classpath /usr/local/tomcat/webapps/ROOT/WEB-INF/classes:/usr/local/tomcat/lib/servlet-api.jar -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes /tmp/app/src/java/Servlet/CambiarClaveServlet.java \
    && rm -rf /tmp/app /tmp/app-source.zip

EXPOSE 8080
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/\" /usr/local/tomcat/conf/server.xml && catalina.sh run"]