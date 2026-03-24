#!/usr/bin/env python3
"""
生成 OpenClaw 技能库的 HTML 页面
"""
import os
import json
from pathlib import Path

OPENCLAW_PATH = Path.home() / ".openclaw"
SKILLS_PATH = OPENCLAW_PATH / "workspace" / "skills"
OUTPUT_PATH = SKILLS_PATH / "skills.html"


def get_skill_info(skill_dir: Path) -> dict:
    """读取技能信息"""
    skill_md = skill_dir / "SKILL.md"

    name = skill_dir.name
    description = ""
    version = "v1.0.0"

    if skill_md.exists():
        with open(skill_md, 'r', encoding='utf-8') as f:
            content = f.read()
            lines = content.split('\n')
            for line in lines:
                if line.startswith('# ') and not description:
                    description = line[2:].strip()
                elif 'Version:' in line:
                    # 提取版本号
                    version = line.split(':')[-1].strip().strip('*')

    return {
        'name': name,
        'description': description,
        'version': version,
        'path': str(skill_dir)
    }


def generate_html(skills: list) -> str:
    """生成 HTML 页面"""
    skills_json = json.dumps(skills, ensure_ascii=False)
    skill_count = len(skills)

    # 使用 HTML 模板，避免 f-string 与 JS 模板冲突
    html = '''<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>OpenClaw 技能库</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            min-height: 100vh;
            padding: 24px;
            color: #fff;
        }
        .header {
            text-align: center;
            margin-bottom: 32px;
        }
        .header h1 {
            font-size: 28px;
            margin-bottom: 8px;
        }
        .header p {
            color: #888;
        }
        .search-box {
            max-width: 600px;
            margin: 0 auto 24px;
        }
        .search-box input {
            width: 100%;
            padding: 12px 20px;
            border: none;
            border-radius: 8px;
            background: rgba(255,255,255,0.1);
            color: #fff;
            font-size: 16px;
            outline: none;
        }
        .search-box input::placeholder {
            color: #666;
        }
        .search-box input:focus {
            background: rgba(255,255,255,0.15);
        }
        .skills-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
            max-width: 1200px;
            margin: 0 auto;
        }
        .skill-card {
            background: rgba(255,255,255,0.08);
            border-radius: 12px;
            padding: 20px;
            cursor: pointer;
            transition: all 0.2s;
            border: 1px solid rgba(255,255,255,0.1);
        }
        .skill-card:hover {
            background: rgba(255,255,255,0.12);
            transform: translateY(-2px);
            border-color: rgba(255,255,255,0.2);
        }
        .skill-card h3 {
            font-size: 18px;
            margin-bottom: 8px;
            color: #4fc3f7;
        }
        .skill-card .description {
            color: #aaa;
            font-size: 14px;
            margin-bottom: 12px;
            line-height: 1.4;
        }
        .skill-card .version {
            display: inline-block;
            background: rgba(79, 195, 247, 0.2);
            color: #4fc3f7;
            padding: 4px 10px;
            border-radius: 4px;
            font-size: 12px;
        }
        .skill-card .path {
            color: #666;
            font-size: 12px;
            margin-top: 12px;
            word-break: break-all;
        }
        .no-results {
            text-align: center;
            color: #666;
            padding: 40px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>🛠️ OpenClaw 技能库</h1>
        <p>共 ''' + str(skill_count) + ''' 个技能</p>
    </div>

    <div class="search-box">
        <input type="text" id="searchInput" placeholder="搜索技能..." oninput="filterSkills()">
    </div>

    <div class="skills-grid" id="skillsGrid">
        <!-- 技能卡片将通过 JS 渲染 -->
    </div>

    <script>
        const skills = ''' + skills_json + ''';

        function renderSkills(skillsToRender) {
            const grid = document.getElementById('skillsGrid');

            if (skillsToRender.length === 0) {
                grid.innerHTML = '<div class="no-results">没有找到匹配的技能</div>';
                return;
            }

            grid.innerHTML = skillsToRender.map(skill => `
                <div class="skill-card" onclick="openSkillFolder('${skill.path}')">
                    <h3>📦 ${skill.name}</h3>
                    <p class="description">${skill.description || '暂无描述'}</p>
                    <span class="version">${skill.version}</span>
                    <p class="path">${skill.path}</p>
                </div>
            `).join('');
        }

        function openSkillFolder(path) {
            // 使用 file:// 协议打开文件夹
            window.location.href = 'file://' + path;
        }

        function filterSkills() {
            const query = document.getElementById('searchInput').value.toLowerCase();
            const filtered = skills.filter(skill =>
                skill.name.toLowerCase().includes(query) ||
                (skill.description && skill.description.toLowerCase().includes(query))
            );
            renderSkills(filtered);
        }

        // 初始渲染
        renderSkills(skills);
    </script>
</body>
</html>'''

    return html


def main():
    """主函数"""
    if not SKILLS_PATH.exists():
        print(f"Skills path does not exist: {SKILLS_PATH}")
        return

    # 读取所有技能
    skills = []
    for item in SKILLS_PATH.iterdir():
        if item.is_dir() and not item.name.startswith('.'):
            skill_info = get_skill_info(item)
            skills.append(skill_info)

    # 按名称排序
    skills.sort(key=lambda x: x['name'])

    # 生成 HTML
    html = generate_html(skills)

    # 写入文件
    with open(OUTPUT_PATH, 'w', encoding='utf-8') as f:
        f.write(html)

    print(f"Generated {OUTPUT_PATH} with {len(skills)} skills")


if __name__ == '__main__':
    main()
