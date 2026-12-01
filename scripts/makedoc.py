#!/usr/bin/env python
import json
import re
import sys
from pathlib import Path

from jinja2 import Environment, FileSystemLoader, Template, select_autoescape
from jinja2.utils import markupsafe


def make_index(data: dict) -> dict[str, dict]:
    """
    >>> data = {'id': 'x', 'rel': ['y', 'z']}
    >>> index_by = make_index(data)
    >>> data in index_by['id']['x']
    True
    >>> data in index_by['rel']['y']
    True
    >>> data in index_by['rel']['z']
    True
    """
    index_by: dict[str, dict] = {}
    graph = data['@graph'] if '@graph' in data else as_list(data)

    for entity in graph:
        for key, value in entity.items():
            values = as_list(value)
            for value in values:
                if isinstance(value, str):
                    index_by.setdefault(key, {}).setdefault(value, []).append(entity)

    return index_by


def as_list(o: object) -> list:
    return o if isinstance(o, list) else [o] if o is not None else []


PKG_DIR = Path(__file__).parent

env = Environment(
    loader=FileSystemLoader(PKG_DIR),
    autoescape=select_autoescape(),
    auto_reload=True,
)

env.tests['regex_search'] = lambda v, m: re.search(m, v) is not None


def get_template_for_entity(entity) -> Template:
    entity_type = entity['type']
    return env.get_template(f'templates/{entity_type.lower()}.html')


def render(index_by: dict, about: str, prefixes: dict, out) -> None:
    id_key = 'id'
    lang = 'en'

    def deref(ref) -> dict:
        if isinstance(ref, list):
            ref = ref[0]
        return index_by[id_key].get(ref, [{id_key: ref}])[0]

    def slug(id: str) -> str:
        return id.removeprefix(about)

    def href(id: str) -> str:
        if id.startswith(about):
            return '#' + id.removeprefix(about)

        if '://' not in id and ':' in id:
            pfx, lname = id.split(':', 1)
            if pfx in prefixes:
                return prefixes[pfx] + lname

        return id

    entity = deref(about)

    template = get_template_for_entity(entity)

    for s in template.generate(
        prefixes=prefixes,
        index_by=index_by,
        make_hierarchy=make_hierarchy,
        deref=deref,
        href=href,
        slug=slug,
        lang='en',
        main_entity=entity,
    ):
        out.write(s)


def make_hierarchy(terms, baserel):
    nodemap = {}
    toplevel = []
    for term in terms:
        if 'id' not in term:
            continue
        node = nodemap[term['id']] = (term, [])
        if baserel not in term:
            toplevel.append(node)
    for term in terms:
        if baserel in term:
            for base_id in term[baserel]:
                basenode = nodemap.setdefault(base_id, [None, []])
                basenode[1].append(nodemap[term['id']])
    return toplevel


def main() -> None:
    args = sys.argv[1:]
    source = args.pop(0)
    about = args.pop(0)
    contextpath = args.pop(0) if args else None

    with open(source) as f:
        data = json.load(f)

    prefixes: dict[str, str] = {}
    if contextpath:
        with open(contextpath) as f:
            context = json.load(f)["@context"]
            for k, v in context.items():
                if isinstance(v, str) and v.endswith(('#', '/')):
                    prefixes[k] = v

    index_by = make_index(data)

    render(index_by, about, prefixes, sys.stdout)


if __name__ == '__main__':
    main()
