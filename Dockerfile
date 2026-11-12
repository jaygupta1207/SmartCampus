
FROM tomcat:10.1-jdk25-temurin

RUN rm -rf /usr/local/tomcat/webapps/ROOT

COPY src/main/webapp/ /usr/local/tomcat/webapps/ROOT/

RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes
COPY src/main/java/ /app/src/
RUN find /app/src -name "*.java" > /tmp/sources.txt && javac -cp "/usr/local/tomcat/lib/*:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes @/tmp/sources.txt
