from pathlib import Path
from urllib.request import urlretrieve

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_AUTO_SHAPE_TYPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt


ROOT = Path(__file__).resolve().parents[1]
OUTPUT_DIR = ROOT / "docs" / "presentation"
OUTPUT_PATH = OUTPUT_DIR / "Hear_Assist_Proposal_Premium.pptx"
LOGO_PATH = ROOT / "logo.png"
TOOL_LOGO_DIR = OUTPUT_DIR / "assets" / "tool_logos"


COLORS = {
    "bg": RGBColor(13, 17, 30),
    "bg2": RGBColor(22, 27, 46),
    "accent": RGBColor(48, 209, 255),
    "accent2": RGBColor(139, 92, 246),
    "text": RGBColor(238, 244, 255),
    "muted": RGBColor(170, 184, 204),
    "good": RGBColor(35, 196, 144),
}

TOOL_LOGOS = [
    ("Flutter", "flutter.png", "https://logo.clearbit.com/flutter.dev"),
    ("Supabase", "supabase.png", "https://logo.clearbit.com/supabase.com"),
    ("Gemini", "gemini.png", "https://logo.clearbit.com/google.com"),
    ("Riverpod", "riverpod.png", "https://logo.clearbit.com/riverpod.dev"),
    ("GoRouter", "gorouter.png", "https://logo.clearbit.com/pub.dev"),
    ("PostgreSQL", "postgres.png", "https://logo.clearbit.com/postgresql.org"),
    ("Material3", "material.png", "https://logo.clearbit.com/m3.material.io"),
    ("Lottie", "lottie.png", "https://logo.clearbit.com/lottiefiles.com"),
]


def set_slide_background(slide):
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = COLORS["bg"]

    # top banner
    top = slide.shapes.add_shape(
        MSO_AUTO_SHAPE_TYPE.RECTANGLE, Inches(0), Inches(0), Inches(13.33), Inches(0.6)
    )
    top.fill.solid()
    top.fill.fore_color.rgb = COLORS["bg2"]
    top.line.fill.background()

    # accent bar
    accent = slide.shapes.add_shape(
        MSO_AUTO_SHAPE_TYPE.RECTANGLE, Inches(0), Inches(0.58), Inches(13.33), Inches(0.06)
    )
    accent.fill.solid()
    accent.fill.fore_color.rgb = COLORS["accent"]
    accent.line.fill.background()


def add_title(slide, title, subtitle=None):
    t = slide.shapes.add_textbox(Inches(0.8), Inches(0.9), Inches(11.8), Inches(1.0))
    tf = t.text_frame
    tf.clear()
    p = tf.paragraphs[0]
    p.text = title
    p.font.size = Pt(38)
    p.font.bold = True
    p.font.color.rgb = COLORS["text"]

    if subtitle:
        s = slide.shapes.add_textbox(Inches(0.8), Inches(1.8), Inches(11.8), Inches(0.7))
        sf = s.text_frame
        sf.text = subtitle
        sf.paragraphs[0].font.size = Pt(18)
        sf.paragraphs[0].font.color.rgb = COLORS["muted"]


def add_logo(slide):
    if LOGO_PATH.exists():
        slide.shapes.add_picture(str(LOGO_PATH), Inches(11.7), Inches(0.08), height=Inches(0.45))


def add_bullets(slide, items, left=0.9, top=2.6, width=11.8, height=4.5):
    box = slide.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height))
    tf = box.text_frame
    tf.clear()
    for idx, item in enumerate(items):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.text = item
        p.level = 0
        p.font.size = Pt(24 if len(items) <= 4 else 20)
        p.font.color.rgb = COLORS["text"]
        p.space_after = Pt(8)


def add_tag(slide, text):
    tag = slide.shapes.add_shape(
        MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, Inches(0.9), Inches(6.7), Inches(3.2), Inches(0.5)
    )
    tag.fill.solid()
    tag.fill.fore_color.rgb = COLORS["accent2"]
    tag.line.fill.background()
    tf = tag.text_frame
    tf.text = text
    tf.paragraphs[0].alignment = PP_ALIGN.CENTER
    tf.paragraphs[0].font.bold = True
    tf.paragraphs[0].font.color.rgb = COLORS["text"]
    tf.paragraphs[0].font.size = Pt(14)


def add_two_column(slide, left_title, left_items, right_title, right_items):
    lt = slide.shapes.add_textbox(Inches(0.9), Inches(2.3), Inches(5.8), Inches(0.6))
    lt.text_frame.text = left_title
    lt.text_frame.paragraphs[0].font.size = Pt(24)
    lt.text_frame.paragraphs[0].font.bold = True
    lt.text_frame.paragraphs[0].font.color.rgb = COLORS["accent"]

    rt = slide.shapes.add_textbox(Inches(7.0), Inches(2.3), Inches(5.4), Inches(0.6))
    rt.text_frame.text = right_title
    rt.text_frame.paragraphs[0].font.size = Pt(24)
    rt.text_frame.paragraphs[0].font.bold = True
    rt.text_frame.paragraphs[0].font.color.rgb = COLORS["accent"]

    add_bullets(slide, left_items, left=0.9, top=2.9, width=5.8, height=3.8)
    add_bullets(slide, right_items, left=7.0, top=2.9, width=5.4, height=3.8)


def add_footer(slide, text):
    b = slide.shapes.add_textbox(Inches(9.2), Inches(6.9), Inches(3.9), Inches(0.3))
    b.text_frame.text = text
    b.text_frame.paragraphs[0].alignment = PP_ALIGN.RIGHT
    b.text_frame.paragraphs[0].font.size = Pt(11)
    b.text_frame.paragraphs[0].font.color.rgb = COLORS["muted"]


def add_file_reference(slide, title, path):
    card = slide.shapes.add_shape(
        MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, Inches(0.9), Inches(2.4), Inches(11.6), Inches(1.0)
    )
    card.fill.solid()
    card.fill.fore_color.rgb = COLORS["bg2"]
    card.line.color.rgb = COLORS["accent2"]
    card.line.width = Pt(1.2)
    tf = card.text_frame
    tf.text = title
    tf.paragraphs[0].font.bold = True
    tf.paragraphs[0].font.size = Pt(17)
    tf.paragraphs[0].font.color.rgb = COLORS["text"]
    p2 = tf.add_paragraph()
    p2.text = str(path)
    p2.font.size = Pt(14)
    p2.font.color.rgb = COLORS["muted"]


def ensure_tool_logos():
    def create_placeholder_logo(path: Path, label: str):
        try:
            from PIL import Image, ImageDraw, ImageFont
        except Exception:
            return

        img = Image.new("RGB", (256, 256), (22, 27, 46))
        draw = ImageDraw.Draw(img)
        draw.rounded_rectangle((8, 8, 248, 248), radius=28, outline=(48, 209, 255), width=6)
        initials = "".join(part[0] for part in label.replace("3", "").split() if part)[:3].upper()
        try:
            font = ImageFont.truetype("arial.ttf", 92)
            font_small = ImageFont.truetype("arial.ttf", 28)
        except Exception:
            font = ImageFont.load_default()
            font_small = ImageFont.load_default()

        bbox = draw.textbbox((0, 0), initials, font=font)
        tw = bbox[2] - bbox[0]
        th = bbox[3] - bbox[1]
        draw.text(((256 - tw) / 2, (256 - th) / 2 - 20), initials, font=font, fill=(238, 244, 255))

        lb = draw.textbbox((0, 0), label, font=font_small)
        lw = lb[2] - lb[0]
        draw.text(((256 - lw) / 2, 206), label, font=font_small, fill=(170, 184, 204))
        img.save(path)

    TOOL_LOGO_DIR.mkdir(parents=True, exist_ok=True)
    for label, filename, url in TOOL_LOGOS:
        target = TOOL_LOGO_DIR / filename
        if target.exists():
            continue
        try:
            urlretrieve(url, target)
        except Exception:
            # Fallback local badge so the slide always shows tool visual marks.
            create_placeholder_logo(target, label)


def add_tool_logos(slide):
    ensure_tool_logos()
    start_x = 0.9
    start_y = 4.25
    cell_w = 2.95
    cell_h = 1.15
    cols = 4

    for idx, (name, filename, _) in enumerate(TOOL_LOGOS):
        row = idx // cols
        col = idx % cols
        x = Inches(start_x + col * cell_w)
        y = Inches(start_y + row * cell_h)

        card = slide.shapes.add_shape(
            MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, x, y, Inches(2.7), Inches(0.95)
        )
        card.fill.solid()
        card.fill.fore_color.rgb = COLORS["bg2"]
        card.line.color.rgb = COLORS["accent2"]
        card.line.width = Pt(1)

        logo_path = TOOL_LOGO_DIR / filename
        if logo_path.exists():
            slide.shapes.add_picture(str(logo_path), x + Inches(0.12), y + Inches(0.18), height=Inches(0.58))

        tx = slide.shapes.add_textbox(x + Inches(0.85), y + Inches(0.24), Inches(1.7), Inches(0.5))
        tf = tx.text_frame
        tf.text = name
        tf.paragraphs[0].font.size = Pt(14)
        tf.paragraphs[0].font.bold = True
        tf.paragraphs[0].font.color.rgb = COLORS["text"]


def add_use_case_diagram_slide(prs, blank):
    slide = prs.slides.add_slide(blank)
    set_slide_background(slide)
    add_logo(slide)
    add_title(slide, "Use Case Diagram", "Main interactions between Student and Hear Assist")

    actor = slide.shapes.add_shape(
        MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, Inches(0.9), Inches(2.8), Inches(1.8), Inches(2.8)
    )
    actor.fill.solid()
    actor.fill.fore_color.rgb = COLORS["bg2"]
    actor.line.color.rgb = COLORS["accent"]
    actor.text_frame.text = "Student"
    actor.text_frame.paragraphs[0].alignment = PP_ALIGN.CENTER
    actor.text_frame.paragraphs[0].font.color.rgb = COLORS["text"]
    actor.text_frame.paragraphs[0].font.bold = True
    actor.text_frame.paragraphs[0].font.size = Pt(16)

    system = slide.shapes.add_shape(
        MSO_AUTO_SHAPE_TYPE.ROUNDED_RECTANGLE, Inches(3.2), Inches(2.5), Inches(8.9), Inches(3.6)
    )
    system.fill.solid()
    system.fill.fore_color.rgb = COLORS["bg2"]
    system.line.color.rgb = COLORS["accent2"]
    system.text_frame.text = "Hear Assist System"
    system.text_frame.paragraphs[0].font.color.rgb = COLORS["accent"]
    system.text_frame.paragraphs[0].font.bold = True
    system.text_frame.paragraphs[0].font.size = Pt(14)

    use_cases = [
        ("Sign In / Sign Up", 3.7, 3.0),
        ("Record Lecture", 6.3, 3.0),
        ("Process Lecture", 8.9, 3.0),
        ("View Transcript & Summary", 4.8, 4.3),
        ("Export/Share Word", 7.8, 4.3),
    ]
    for name, cx, cy in use_cases:
        oval = slide.shapes.add_shape(
            MSO_AUTO_SHAPE_TYPE.OVAL, Inches(cx), Inches(cy), Inches(2.4), Inches(0.85)
        )
        oval.fill.solid()
        oval.fill.fore_color.rgb = COLORS["bg"]
        oval.line.color.rgb = COLORS["accent"]
        oval.line.width = Pt(1.4)
        tf = oval.text_frame
        tf.text = name
        tf.paragraphs[0].alignment = PP_ALIGN.CENTER
        tf.paragraphs[0].font.size = Pt(13)
        tf.paragraphs[0].font.color.rgb = COLORS["text"]

    add_footer(slide, "Hear Assist Proposal | Use Case Diagram")


def build():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    prs = Presentation()
    prs.slide_width = Inches(13.33)
    prs.slide_height = Inches(7.5)
    blank = prs.slide_layouts[6]

    slides = [
        (
            "Hear Assist",
            "Graduation Proposal - Premium Edition",
            [
                "AI-powered lecture assistant for students with hearing difficulties",
                "Recording, transcription, summarization, and Word export",
                "Built with Flutter + Supabase + Gemini",
            ],
            "Project Vision",
        ),
        (
            "Problem Statement",
            "What challenge are we solving?",
            [
                "Students with hearing difficulties miss key lecture details",
                "Long lectures are difficult to capture manually in real time",
                "Existing tools are fragmented and not education-focused",
            ],
            "Need Analysis",
        ),
        (
            "Project Objectives",
            "Strategic goals of Hear Assist",
            [
                "Capture full lecture audio reliably",
                "Convert speech into structured transcript",
                "Generate concise AI summary and key concepts",
                "Export/share notes in Word format safely",
            ],
            "Objectives",
        ),
        (
            "Stakeholders and Users",
            "Who benefits from the system?",
            [
                "Primary users: university students with hearing challenges",
                "Secondary users: course coordinators and academic support units",
                "Operations: development and platform maintainers",
            ],
            "User Analysis",
        ),
        (
            "Core Features",
            "Current product capabilities",
            [
                "Authentication and secure user session",
                "Lecture recording and upload",
                "AI transcript and summary generation",
                "Word export and lecture artifact management",
                "Profile and settings management",
            ],
            "Feature Set",
        ),
        (
            "Tools and Technologies",
            "Production-oriented stack",
            [
                "Flutter 3.22+, Riverpod, GoRouter, Material 3",
                "Supabase Auth, Postgres, Storage, Edge Functions",
                "Gemini AI for transcription and summarization",
                "Lottie animations and premium UI components",
            ],
            "Tech Stack",
        ),
        (
            "System Architecture",
            "Component-level architecture",
            [
                "Mobile app orchestrates recording and user workflows",
                "Supabase provides auth, database, and storage backbone",
                "Edge function executes AI processing and updates lifecycle state",
                "Gemini returns structured transcript + summary payload",
            ],
            "Architecture",
        ),
        (
            "Database Design Overview",
            "Normalized schema with security boundaries",
            [
                "Core aggregate: lectures",
                "Supporting entities: transcripts, summaries, artifacts, jobs, shares",
                "User entities: profiles and user_settings",
                "Organization entities: optional courses",
            ],
            "Data Model",
        ),
        (
            "Security and RLS Strategy",
            "Data isolation by authenticated ownership",
            [
                "RLS enabled for all sensitive public tables",
                "auth.uid() ownership checks for CRUD policies",
                "Storage paths scoped by user id folder prefix",
                "Private bucket for lecture files",
            ],
            "Security",
        ),
        (
            "Lecture Processing Lifecycle",
            "End-to-end runtime flow",
            [
                "Create lecture row with processing status",
                "Upload audio to private storage",
                "Invoke process-lecture edge function",
                "Generate DOCX and persist AI results",
                "Mark completed or failed with error_message",
            ],
            "Process Flow",
        ),
        (
            "Functional Requirements",
            "Must-have capabilities",
            [
                "FR1: User authentication and session management",
                "FR2: Lecture recording and secure upload",
                "FR3: AI transcript and summary generation",
                "FR4: Export and sharing of lecture outputs",
                "FR5: User profile and preference settings",
            ],
            "System Analysis",
        ),
        (
            "Non-Functional Requirements",
            "Quality attributes",
            [
                "Security: strict RLS and private storage policies",
                "Reliability: robust status/error lifecycle tracking",
                "Scalability: serverless edge processing model",
                "Maintainability: modular architecture and schema versioning",
                "Usability: intuitive premium mobile-first UX",
            ],
            "System Analysis",
        ),
        (
            "Use Case Perspective",
            "Representative user interactions",
            [
                "Sign up/sign in",
                "Record lecture",
                "Trigger processing",
                "View transcript and summary",
                "Export and share",
            ],
            "Use Cases",
        ),
        (
            "Risks and Mitigation",
            "Engineering and operational risk management",
            [
                "AI service latency/failure -> retries + failed status tracking",
                "Policy misconfiguration -> strict owner predicates + checks",
                "Signed URL expiry -> storage path as source-of-truth",
                "Large media handling -> edge pipeline and storage strategy",
            ],
            "Risk Plan",
        ),
        (
            "Current Project Status",
            "What has been implemented",
            [
                "Authentication and onboarding flow",
                "Lecture dashboard/record/detail/settings screens",
                "Supabase schema with RLS and storage policies",
                "Edge function process-lecture integrated with Gemini",
            ],
            "Progress",
        ),
        (
            "Roadmap",
            "Planned next milestones",
            [
                "Enhance analytics and lecturer/course intelligence",
                "Improve sharing workflows and access controls",
                "Add richer accessibility and localization options",
                "Introduce observability dashboards for job processing",
            ],
            "Future Work",
        ),
        (
            "UML and Documentation Assets",
            "Generated engineering artifacts",
            [
                "Public schema ERD (PlantUML)",
                "Auth/Storage integration ERD (PlantUML)",
                "Full consolidated ERD (PlantUML)",
                "Architecture and processing block diagrams (PlantUML)",
            ],
            "Documentation",
        ),
        (
            "Business Value",
            "Expected project impact",
            [
                "Improves accessibility and learning outcomes",
                "Reduces note-taking burden during long lectures",
                "Creates reusable structured study materials",
                "Enables scalable educational support workflows",
            ],
            "Impact",
        ),
        (
            "Conclusion",
            "Why Hear Assist is a strong graduation project",
            [
                "Clear problem with measurable educational impact",
                "Strong technical depth across mobile + cloud + AI",
                "Production-aware architecture and security posture",
                "Ready for iterative enhancement and deployment",
            ],
            "Summary",
        ),
        (
            "Thank You",
            "Questions and discussion",
            [
                "Hear Assist proposal package is ready",
                "Documentation and diagrams are included with the project",
            ],
            "Q&A",
        ),
    ]

    for idx, (title, subtitle, bullets, tag) in enumerate(slides, start=1):
        slide = prs.slides.add_slide(blank)
        set_slide_background(slide)
        add_logo(slide)
        add_title(slide, title, subtitle)
        add_bullets(slide, bullets)
        if title == "Tools and Technologies":
            add_tool_logos(slide)
        add_tag(slide, tag)
        add_footer(slide, f"Hear Assist Proposal | Slide {idx}/{len(slides)}")

    add_use_case_diagram_slide(prs, blank)

    # Dedicated references to created UML and analysis artifacts
    ref_titles = [
        ("Database Analysis Document", ROOT / "docs" / "analysis" / "database_system_analysis.md"),
        ("Public ERD (PlantUML)", ROOT / "docs" / "uml" / "erd_public_schema.puml"),
        ("Auth + Storage ERD (PlantUML)", ROOT / "docs" / "uml" / "erd_auth_storage_integration.puml"),
        ("Full ERD (PlantUML)", ROOT / "docs" / "uml" / "erd_full_consolidated.puml"),
        ("Architecture Block Diagram (PlantUML)", ROOT / "docs" / "architecture" / "block_diagram_project_architecture.puml"),
        ("Processing Flow Diagram (PlantUML)", ROOT / "docs" / "architecture" / "block_diagram_processing_flow.puml"),
        ("Use Case Diagram (PlantUML)", ROOT / "docs" / "uml" / "use_case_diagram.puml"),
    ]

    for title, path in ref_titles:
        slide = prs.slides.add_slide(blank)
        set_slide_background(slide)
        add_logo(slide)
        add_title(slide, "Implementation Artifacts", "Source files generated in this package")
        add_file_reference(slide, title, path)
        add_bullets(
            slide,
            [
                "This artifact is directly usable for technical report appendices.",
                "PlantUML files can be rendered to PNG/SVG with any PlantUML runtime.",
            ],
            left=0.9,
            top=4.0,
            width=11.8,
            height=2.0,
        )
        add_footer(slide, "Hear Assist Proposal | Artifact Reference")

    prs.save(str(OUTPUT_PATH))
    print(f"Generated: {OUTPUT_PATH}")


if __name__ == "__main__":
    build()
