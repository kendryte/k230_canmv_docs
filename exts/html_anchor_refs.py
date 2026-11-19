"""Let MyST resolve ordinary Markdown links to empty HTML anchors."""

import re

from docutils import nodes
from sphinx.transforms import SphinxTransform


EMPTY_ANCHOR = re.compile(
    r"""\s*<a\s+(?:id|name)=(["'])([^"'<>]+)\1\s*>\s*</a>\s*""",
    re.IGNORECASE,
)


class RegisterHtmlAnchors(SphinxTransform):
    # Register aliases before MyST resolves local fragment links (priority 879).
    default_priority = 878

    def apply(self):
        slugs = getattr(self.document, "myst_slugs", None)
        if slugs is None:
            return

        candidates = [
            raw
            for raw in self.document.findall(nodes.raw)
            if "html" in raw.get("format", "").split()
        ]
        # Inline HTML anchors are parsed as separate opening/closing raw nodes.
        candidates.extend(
            paragraph
            for paragraph in self.document.findall(nodes.paragraph)
            if paragraph.children
            and all(
                (isinstance(child, nodes.raw) and child.get("format") == "html")
                or (isinstance(child, nodes.Text) and not child.strip())
                for child in paragraph.children
            )
        )
        for node in candidates:
            match = EMPTY_ANCHOR.fullmatch(node.astext())
            if match is None:
                continue

            anchor = match.group(2)
            if anchor not in self.document.ids:
                target = nodes.target("", "", ids=[anchor])
                target.source = node.source
                target.line = node.line
                node.replace_self(target)
                self.document.note_explicit_target(target)
            else:
                # The heading may already provide this ID.
                node.parent.remove(node)

            slugs.setdefault(anchor, (node.line, anchor, anchor))

        self.env.metadata[self.env.docname]["myst_slugs"] = slugs


def setup(app):
    app.add_transform(RegisterHtmlAnchors)
    return {"parallel_read_safe": True, "parallel_write_safe": True}

