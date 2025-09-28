package com.xct.ai.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PageController {

    @GetMapping({"/","/index","/"})
    public String aiPage() {
        // forward 到静态资源（static 目录）
        return "forward:/index.html";
    }
}
