from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "output" / "pdf"
OUT.mkdir(parents=True, exist_ok=True)
PDF = OUT / "MoonCachePolicyKit_项目申报书.pdf"


def register_font() -> str:
    for item in [
        Path(r"C:\Windows\Fonts\msyh.ttc"),
        Path(r"C:\Windows\Fonts\simsun.ttc"),
        Path(r"C:\Windows\Fonts\simhei.ttf"),
    ]:
        if item.exists():
            pdfmetrics.registerFont(TTFont("ProjectCN", str(item)))
            return "ProjectCN"
    return "Helvetica"


FONT = register_font()
styles = getSampleStyleSheet()
styles.add(ParagraphStyle("TitleCN", parent=styles["Title"], fontName=FONT, fontSize=18, leading=24, alignment=1, spaceAfter=6))
styles.add(ParagraphStyle("SubCN", parent=styles["Normal"], fontName=FONT, fontSize=10, leading=15, alignment=1, textColor=colors.HexColor("#475569"), spaceAfter=7))
styles.add(ParagraphStyle("HeadCN", parent=styles["Heading2"], fontName=FONT, fontSize=12, leading=16, textColor=colors.HexColor("#155e75"), spaceBefore=6, spaceAfter=3))
styles.add(ParagraphStyle("BodyCN", parent=styles["Normal"], fontName=FONT, fontSize=9.1, leading=13.6, textColor=colors.HexColor("#111827")))


def p(text: str, style: str = "BodyCN"):
    return Paragraph(text, styles[style])


def section(title: str, body: str):
    return [p(title, "HeadCN"), p(body)]


def main() -> None:
    doc = SimpleDocTemplate(str(PDF), pagesize=A4, leftMargin=17 * mm, rightMargin=17 * mm, topMargin=15 * mm, bottomMargin=15 * mm)
    story = [
        p("MoonCachePolicyKit 项目申报书", "TitleCN"),
        p("面向 MoonBit 的缓存准入、淘汰策略与访问轨迹模拟基础库", "SubCN"),
    ]
    info = [
        ["项目名称", "MoonCachePolicyKit"],
        ["参赛者", "陈宗洲"],
        ["联系方式", "19067593303"],
        ["GitHub 仓库", "https://github.com/ZCZ6696/MoonCachePolicyKit"],
        ["GitLink 仓库", "https://www.gitlink.org.cn/CZZ9996/MoonCachePolicyKit"],
        ["项目方向", "MoonBit 系统基础库 / 缓存策略与性能模拟"],
        ["是否移植项目", "否，面向 MoonBit 生态的原创基础库"],
    ]
    table = Table(info, colWidths=[30 * mm, 130 * mm])
    table.setStyle(TableStyle([
        ("FONTNAME", (0, 0), (-1, -1), FONT),
        ("FONTSIZE", (0, 0), (-1, -1), 8.5),
        ("BACKGROUND", (0, 0), (0, -1), colors.HexColor("#ecfeff")),
        ("TEXTCOLOR", (0, 0), (0, -1), colors.HexColor("#155e75")),
        ("GRID", (0, 0), (-1, -1), 0.25, colors.HexColor("#cbd5e1")),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("TOPPADDING", (0, 0), (-1, -1), 4),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
    ]))
    story += [table, Spacer(1, 4 * mm)]
    story += section("项目简介", "MoonCachePolicyKit 面向缓存系统、查询加速、编译缓存、边缘缓存和教学模拟场景，提供缓存准入、LRU/LFU 淘汰、访问轨迹回放、命中率统计和 JSON 摘要能力。项目不实现具体存储后端，而是沉淀可复用的缓存策略语义。")
    story += section("核心功能", "项目实现 AccessEvent、CacheEntry、CacheState、FrequencySketch、CacheRuntime、TraceStats 等公开模型；支持 weighted entry、频率阈值准入、LRU/LFU victim 选择、evict_until_fit、run_trace 和稳定 JSON 输出。测试覆盖准入阈值、命中、拒绝、淘汰、轨迹统计、空轨迹和超大对象。")
    story += section("创新点与价值", "MoonBit 生态中不少项目内部会使用 cache，但缺少独立的缓存策略和轨迹模拟基础库。MoonCachePolicyKit 把缓存策略从具体业务和存储实现中抽离出来，让 MoonBit 工具链、数据处理、WebAssembly 应用、教学实验和性能评估可以复用同一套策略模型。")
    story += section("技术路线", "第一阶段完成缓存状态、准入、淘汰、轨迹回放、统计和 CLI 示例；第二阶段扩展 TinyLFU 近似 sketch、Segmented LRU、weighted LFU 和 benchmark；第三阶段提供真实访问轨迹样例、策略对比报告和更多可视化适配。")
    story += section("验收说明", "仓库包含 GitHub Actions CI，执行 moon check、moon fmt --check、moon info、moon test --target wasm 和 moon test --target wasm-gc。当前本地已通过 14 个测试，并提供 README、架构说明、相关工作说明、验收说明、CLI 示例和申报书。")
    doc.build(story)
    print(PDF)


if __name__ == "__main__":
    main()
