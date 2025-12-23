#!/usr/bin/env python3
"""
{{SCRIPT_NAME}} - {{SCRIPT_DESCRIPTION}}

Usage: {{USAGE_EXAMPLE}}
       {{USAGE_EXAMPLE}} --json    # Output JSON format
"""

import sys
import json
import argparse

def main():
    parser = argparse.ArgumentParser(description="{{SCRIPT_DESCRIPTION}}")
    parser.add_argument("{{ARG_NAME}}", help="{{ARG_DESCRIPTION}}")
    parser.add_argument("--json", action="store_true", help="Output JSON format")
    args = parser.parse_args()

    try:
        # {{SCRIPT_LOGIC}}
        result = perform_operation(args.{{ARG_NAME}})

        # JSON format for programmatic consumption
        if args.json:
            print(json.dumps({"status": "success", "result": result}))
            return

        # Markdown-compatible text format (default)
        print(f"✅ {{OPERATION}} completed successfully")
        print(f"Result: {result}")

    except Exception as e:
        # Error handling
        if args.json:
            print(json.dumps({"status": "error", "error": str(e)}))
            sys.exit(1)

        print(f"❌ Error: {e}", file=sys.stderr)
        sys.exit(1)

def perform_operation({{PARAMETERS}}):
    """{{FUNCTION_DESCRIPTION}}"""
    {{IMPLEMENTATION}}
    return result

if __name__ == "__main__":
    main()
