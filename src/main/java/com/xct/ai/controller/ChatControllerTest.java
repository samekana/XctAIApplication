//package com.xct.ai.controller;
//
//import com.xct.ai.dto.ChatRequest;
//import lombok.RequiredArgsConstructor;
//import org.springframework.ai.chat.client.ChatClient;
//import org.springframework.ai.chat.memory.ChatMemory;
//import org.springframework.ai.chat.messages.Message;
//import org.springframework.ai.chat.messages.UserMessage;
//import org.springframework.ai.chat.messages.AssistantMessage;
//import org.springframework.ai.chat.messages.SystemMessage;
//
//import org.springframework.ai.chat.prompt.ChatOptions;
//import org.springframework.http.MediaType;
//import org.springframework.http.ResponseEntity;
//import org.springframework.web.bind.annotation.*;
//import reactor.core.publisher.Flux;
//
//import java.util.*;
//import java.util.stream.Collectors;
//
//
//@RequiredArgsConstructor
//@RestController
//@RequestMapping("/api")
//public class ChatControllerTest {
//    //@RequiredArgsConstructor 自动接受创建该类
//    private final ChatClient chatClient;
//    private final ChatMemory chatMemory;
//
////    public ChatController(
////                          ChatClient chatClient,
////                          ChatMemory chatMemory) {
////        this.chatClient = chatClient;
////        this.chatMemory = chatMemory;
////    }
//
////    public ChatController(ChatClient.Builder chatClientBuilder) {
////        this.chatClient = chatClientBuilder
////                .defaultSystem("You are a gentle and lovely girl, please answer in a coquettish tone")
////                .defaultAdvisors(new MessageChatMemoryAdvisor(new ChatMemoryRepository()),
////                                 new SimpleLoggerAdvisor())//配置日志Advisor
////                .build();
////    }
//
//    @GetMapping("/chat")
//    public String chat(@RequestParam String prompt) {
//        return chatClient
//                .prompt()
//                .user(prompt)
//                .options(new ChatOptions() {
//                    @Override public String getModel() {
//                        // ★ 在这里明确指定 Bedrock 的 Haiku 模型
//                        return "anthropic.claude-3-haiku-20240307-v1:0";
//                    }
//                    @Override public Integer getMaxTokens() { return 200; }
//                    @Override public Double getTemperature() { return 0.2; }
//                    @Override public Double getTopP() { return null; }
//                    @Override public Integer getTopK() { return null; }
//                    @Override public Double getPresencePenalty() { return null; }
//                    @Override public Double getFrequencyPenalty() { return null; }
//                    @Override public List<String> getStopSequences() { return List.of(); }
//                    @Override public <T extends ChatOptions> T copy() {
//                        // 简单返回自身，满足接口要求
//                        return (T) this;
//                    }
//                })
//                .call()
//                .content();
//    }
////    流式输出
//    @GetMapping(value = "/chat2",
////                可以设置格式，测试是默认utf-8，如果乱码的话可以使用
//                produces = "text/html;charset=utf-8")
//    public Flux<String> chat2(@RequestParam String prompt) {
//        return chatClient
//                .prompt()
//                .user(prompt)
//                .stream()
//                .content();
//    }
//
//    @PostMapping(
//            value="/chat",
//            consumes = MediaType.APPLICATION_JSON_VALUE,
//            produces = MediaType.TEXT_PLAIN_VALUE
//    )
//    public ResponseEntity<String> chat(@RequestHeader(value = "X-Conversation-Id",required = false) String headerConvId,
//                                       @RequestBody ChatRequest req) {
//        String conversation_id = (req.getConversation_id()!=null && !req.getConversation_id().isBlank())
//                ? req.getConversation_id()
//                : headerConvId;
//        //  上下文 messages（你可以接入 Spring AI / 自己的LLM服务）
//        //    这里演示简单回声 + 上下文条数
//        String prompt = req.getPrompt();
////        int hist = (req.getMessages() == null) ? 0 : req.getMessages().size();
////        String reply = "[conv=" + conversation_id + ", hist=" + hist + "] 你问的是：" + prompt;
////        return ResponseEntity.ok(reply);
//
//        // 1) 将前端传来的 [{role, content}] 转为 Spring AI 的 Message 列表
//        List<Message> history = Optional.ofNullable(req.getMessages())
//                .orElse(Collections.emptyList())
//                .stream()
//                .filter(Objects::nonNull)
//                .map(m -> {
//                    // 取 role（默认 user）
//                    final String role = Optional.ofNullable(m.getRole()).orElse("user").toLowerCase();
//
//                    // 兼容两种字段：content / message
//                    String text = null;
//                    try { text = m.getMessage(); } catch (Throwable ignore) {}
//                    if (text == null) {
//                        try { text = m.getMessage(); } catch (Throwable ignore) {}
//                    }
//                    if (text == null || text.isBlank()) return null; // 丢弃空消息
//
//                    // **关键：返回类型写成 Message，避免被推断成 AbstractMessage**
//                    Message out;
//                    switch (role) {
//                        case "assistant":
//                        case "ai":
//                        case "model":
//                            out = new AssistantMessage(text);
//                            break;
//                        case "system":
//                            out = new SystemMessage(text);
//                            break;
//                        default:
//                            out = new UserMessage(text);
//                    }
//                    return out;
//                })
//                .filter(Objects::nonNull)
//                .collect(Collectors.toList());
//
//        // 3) 从 ChatMemory 取该会话已记忆的消息（会话间天然隔离）
//        List<Message> mem = Optional.ofNullable(chatMemory.get(conversation_id))
//                .orElse(Collections.emptyList());
//        // 4) 组装本次完整 Prompt：系统提示（不入库） + 记忆 + 前端带来的会话内历史 + 本次用户问题
//        List<Message> promptSeq = new ArrayList<>();
////        promptSeq.add(new SystemMessage("You are an assistant. Default to Chinese unless the user requests another language.")); // ✅ 不入库
//        if (!mem.isEmpty()) promptSeq.addAll(mem);
//        if (!history.isEmpty()) promptSeq.addAll(history);
//
//        UserMessage userMsg = new UserMessage(prompt);
//        promptSeq.add(userMsg);
//        // 5) 调用模型（无需 advisors / options）
//        var result = chatClient
//                .prompt()
//                .messages(promptSeq)
//                .call();
//
//        String answer = result.content();
//
//        // 6) 仅把“对话轮次”写入记忆（不写 system），避免串会话
//        chatMemory.add(conversation_id, Arrays.asList(
//                userMsg,
//                new AssistantMessage(answer)
//        ));
//        return ResponseEntity.ok(answer);
//
//
////        // 伪代码：将上下文与当前提问交给 ChatClient
////        var response = chatClient
////                .prompt()
////                // ① 开启记忆（不要再传 lambda）
//////                .advisors(new MessageChatMemoryAdvisor(chatMemory))
////                // ② 把会话ID设置进 options（关键！让记忆按ID隔离）
//////                .options(o -> o.conversationId(conversationId))
////                // ③ 你自己的系统提示，建议放这里而不是入库
//////                .system("You are an assistant. Default to Chinese unless user asks otherwise.")
////                // ④ 前端传来的本会话历史（最近N条）
////                .messages(history)
////                .user(prompt)
////                .call()
////                .content();
////        return ResponseEntity.ok(response);
//    }
//}