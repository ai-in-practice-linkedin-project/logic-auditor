"""Input text for every model call. Each builder takes only what that call needs."""

from logic_auditor.protocol import LogicReport, Message

MESSAGE_FORMAT = """Answer with one message in exactly this structure, with nothing before it:
PROOF: <what the message rests on>
ACTION: <what is proposed or done>
RESULT: <the outcome>"""


def gate(
    definition: str,
    k: int,
    message: Message,
    previous: tuple[Message, LogicReport] | None,
) -> str:
    """Logic Agent: its definition, k, the statement and, for k > 1, what the freeze needs."""
    blocks = [definition, f"k = {k}"]
    if previous is not None:
        previous_message, previous_report = previous
        blocks.append(_block("PREVIOUS STATEMENT", previous_message.text))
        blocks.append(_block("REPORT ON THE PREVIOUS STATEMENT", previous_report.text))
    blocks.append(_block("STATEMENT TO ASSESS", message.text))
    return "\n\n".join(blocks)


def correction(k: int, message: Message, report: LogicReport) -> str:
    """Sender of a failed message: only that message and the report on it."""
    return "\n\n".join(
        [
            f"The Logic Agent returned your message. Resubmit it with k = {k}.\n"
            "Correct only the fragments flagged in the report. "
            "Add no new content and change nothing else.",
            MESSAGE_FORMAT,
            _block("YOUR MESSAGE", message.text),
            _block("LOGIC REPORT", report.text),
        ]
    )


def first_proposal(task: str) -> str:
    return "\n\n".join(
        [
            "You are the Designer. Write one proposal for the task.",
            MESSAGE_FORMAT,
            _block("TASK", task),
        ]
    )


def review(task: str, version: int, proposal: Message, previous_review: Message | None) -> str:
    blocks = [
        f"You are the Audit Agent. Review proposal v{version}.\n"
        f"To approve exactly this version, make the whole RESULT section: APPROVE v{version}\n"
        "Otherwise state in RESULT what must change.",
        MESSAGE_FORMAT,
        _block("TASK", task),
        _block(f"PROPOSAL v{version}", proposal.text),
    ]
    if previous_review is not None:
        blocks.append(_block("YOUR PREVIOUS REVIEW", previous_review.text))
    return "\n\n".join(blocks)


def revision(task: str, version: int, proposal: Message, audit: Message) -> str:
    return _designer_reply(
        f"You are the Designer. The Audit Agent did not approve proposal v{version}.\n"
        f"Send the full proposal v{version + 1}.",
        task,
        version,
        proposal,
        audit,
    )


def confirmation(task: str, version: int, proposal: Message, audit: Message) -> str:
    return _designer_reply(
        f"You are the Designer. The Audit Agent approved proposal v{version}.\n"
        f"To confirm exactly this version, make the whole RESULT section: CONFIRM v{version}\n"
        f"Otherwise send the full proposal v{version + 1}.",
        task,
        version,
        proposal,
        audit,
    )


def _designer_reply(
    instruction: str, task: str, version: int, proposal: Message, audit: Message
) -> str:
    return "\n\n".join(
        [
            instruction,
            MESSAGE_FORMAT,
            _block("TASK", task),
            _block(f"PROPOSAL v{version}", proposal.text),
            _block("AUDIT MESSAGE", audit.text),
        ]
    )


def _block(title: str, body: str) -> str:
    return f"=== {title} ===\n{body}"
