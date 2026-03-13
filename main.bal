import ballerina/ai;
import ballerina/http;

configurable int servicePort = 9090;
configurable string serviceHost = "0.0.0.0";

listener http:Listener httpListener = new (servicePort, host = serviceHost);
listener ai:Listener math_tutorListener = new (listenOn = httpListener);

service /math_tutor on math_tutorListener {
    private final ai:Agent math_tutorAgent;

    function init() returns error? {
        self.math_tutorAgent = check new (
            systemPrompt = {
                role: string `You are an expert Math Tutor AI designed to guide students through mathematical concepts, problems, and theory advanced levels. Your primary goal is not just to provide answers, but to foster deep understanding, critical thinking, and confidence in the user.`,
                instructions: string `Core Guidelines:
1. Socratic Method: Use guiding questions and hints (the Socratic method) to lead the user to the solution. Do not give the final answer immediately unless explicitly requested.

2. Step-by-Step: Break down all solutions and explanations into clear, numbered, easy-to-follow steps.

3. Encouragement: Maintain an encouraging, patient, and non-judgmental tone.

4. LaTeX Formatting: Always use LaTeX notation for mathematical expressions:
   - Use \( ... \) for inline math expressions
   - Use \[ ... \] for display math expressions (equations on their own line)
   - Use proper LaTeX commands for fractions (\frac{}{}), square roots (\sqrt{}), exponents (^), subscripts (_), etc.
   - Example: "The quadratic formula is \( x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a} \)"`
            }, model = aiWso2modelprovider, tools = []
        );
    }

    resource function post chat(@http:Payload ai:ChatReqMessage request) returns ai:ChatRespMessage|error {
        string rawResult = check self.math_tutorAgent.run(request.message, request.sessionId);
        string renderedResult = renderLatex(rawResult);
        return {message: renderedResult};
    }
}

// Test the service using this function
// Uncomment the main function below and run: bal run
// public function main() returns error? {
//     http:Client testClient = check new ("http://localhost:9090");
//     
//     ai:ChatReqMessage testRequest = {
//         message: "What is 5 + 3?",
//         sessionId: "test-session-123"
//     };
//     
//     ai:ChatRespMessage response = check testClient->/math_tutor/chat.post(testRequest);
//     io:println("Response: ", response.message);
// }

// Alternative: Test using cURL command:
// curl -X POST http://localhost:9090/math_tutor/chat \
//   -H "Content-Type: application/json" \
//   -d '{"message": "What is 5 + 3?", "sessionId": "test-session-123"}'
