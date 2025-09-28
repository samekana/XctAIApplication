package com.xct.ai.config;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.chat.client.advisor.MessageChatMemoryAdvisor;
import org.springframework.ai.chat.client.advisor.SimpleLoggerAdvisor;
import org.springframework.ai.chat.memory.ChatMemory;
import org.springframework.ai.chat.memory.ChatMemoryRepository;
import org.springframework.ai.chat.memory.InMemoryChatMemoryRepository;
import org.springframework.ai.chat.memory.MessageWindowChatMemory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
//在controller声明了，该类就可以弃用
//也可以封装，controller类调用
public class CommonConfig {
//    @Bean
//    public ChatMemory chatMemory() {
//        return MessageWindowChatMemory.builder()
//                .chatMemoryRepository(new InMemoryChatMemoryRepository())
//                .maxMessages(2)
//                .build();
//    }
//    @Bean
//    public ChatClient chatClient(ChatClient.Builder chatClientBuilder,ChatMemory chatMemory) {
//        MessageChatMemoryAdvisor messageChatMemoryAdvisor = MessageChatMemoryAdvisor
//                .builder(chatMemory)
//                .build();
//        return chatClientBuilder
//                .defaultSystem("You are a gentle and lovely girl, please answer in a coquettish tone")
//                .defaultAdvisors(messageChatMemoryAdvisor,
//                                 new SimpleLoggerAdvisor())//配置日志Advisor
//                .build();
//    }
    // 1)内存仓库（可换成 JDBC/Neo4j/Cassandra 等）
    @Bean
    public ChatMemoryRepository chatMemoryStore() {
        return new InMemoryChatMemoryRepository();
    }

    // 2) 记忆策略：窗口只保留最近2条（保留 system）
    @Bean
    public ChatMemory chatMemory(ChatMemoryRepository repo) {
        return MessageWindowChatMemory.builder()
                .chatMemoryRepository(repo)
                .maxMessages(2)
                .build();
    }

    // 3) 记忆顾问：将“会话记忆”接入 ChatClient
    @Bean
    public MessageChatMemoryAdvisor messageChatMemoryAdvisor(ChatMemory chatMemory) {
        return MessageChatMemoryAdvisor.builder(chatMemory).build();
    }

    // 4) ChatClient：默认挂上顾问
    @Bean
    public ChatClient chatClient(org.springframework.ai.chat.model.ChatModel chatModel,
                                 MessageChatMemoryAdvisor advisor) {
        return ChatClient.builder(chatModel)
                .defaultAdvisors(advisor,
                        new SimpleLoggerAdvisor())
//                .defaultOptions(chatOptions())
                .build();
    }
//    public ChatOptions  chatOptions() {
//        ChatOptions ops = new ChatOptions() {
//            @Override
//            public String getModel() {
//                return "";
//            }
//
//            @Override
//            public Double getFrequencyPenalty() {
//                return 0.0;
//            }
//
//            @Override
//            public Integer getMaxTokens() {
//                return 0;
//            }
//
//            @Override
//            public Double getPresencePenalty() {
//                return 0.0;
//            }
//
//            @Override
//            public List<String> getStopSequences() {
//                return List.of();
//            }
//
//            @Override
//            public Double getTemperature() {
//                return 0.0;
//            }
//
//            @Override
//            public Integer getTopK() {
//                return 0;
//            }
//
//            @Override
//            public Double getTopP() {
//                return 0.0;
//            }
//
//            @Override
//            public <T extends ChatOptions> T copy() {
//                return null;
//            }
//        };


}
