import ballerina/http;
import ballerina/log;
import ballerina/sql;
import ballerinax/oracledb;

type DBConfig record {|
    string host;
    string user;
    string password;
    string database;
    int port;
|};

configurable string dbUser = "wso2";
configurable string dbPassword = "wso2";
configurable DBConfig newdbClient = ?;

// Configure DB connection
final oracledb:Client dbClient = check new ("localhost", dbUser, dbPassword,
    connectionPool = {
        connectionTestQuery: "SELECT 1 FROM DUAL",
        idleTimeout: 20,
        minIdleConnections: 5
    },
    database = "FREEPDB1", port = 1521
);

// Simple Person record mapping
type Person record {|
    int id;
    string name;
    int age;
|};

service /api on new http:Listener(8080) {

    // GET /api/persons
    isolated resource function get persons() returns json|error {
        sql:ParameterizedQuery query = `SELECT ID, NAME, AGE FROM PERSON`;
        stream<Person, sql:Error?> resultStream = dbClient->query(query);

        Person[] persons = [];
        check from Person person in resultStream
            do {
                persons.push(person);
            };
        log:printInfo("Fetched persons: " + persons.toString());
        return persons;
    }

    // GET /api/person/{id}
    isolated resource function get person/[int id]() returns json|error {
        sql:ParameterizedQuery query = `SELECT ID, NAME, AGE FROM PERSON WHERE ID = ${id}`;
        Person person = check dbClient->queryRow(query);
        log:printInfo("Fetched person: " + person.toString());
        return person;
    }
}
