import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('apply', ROOT / 'tools/apply.py')
apply = importlib.util.module_from_spec(spec)
spec.loader.exec_module(apply)


def entry(source='"Hello \\(name)"', translated='你好，⟦0⟧'):
    raw=source.encode(); a=raw.index(b'\\('); b=raw.rindex(b')')+1
    return dict(path='Example.swift',start=0,end=len(raw),line=1,source=source,text='Hello ⟦0⟧',
                expressions=[raw[a:b].decode()],expressionRanges=[[a,b]],opening='"',closing='"',
                translation=translated,omittedEnglishGrammar={})


class CatalogTests(unittest.TestCase):
    def test_every_reviewed_entry_has_valid_placeholders(self):
        for row in apply.load_catalog():
            with self.subTest(path=row['path'],line=row['line']): apply.validate_entry(row)

    def test_original_interpolation_and_english_branch_are_preserved(self):
        r=entry(); output=apply.rewrite(r['source'].encode(),[r]).decode()
        self.assertEqual(output,'(CraL10n.isChinese ? "你好，\\(name)" : "Hello \\(name)")')

    def test_missing_variable_is_rejected(self):
        with self.assertRaises(ValueError): apply.validate_entry(entry(translated='你好'))

    def test_duplicate_variable_is_rejected(self):
        with self.assertRaises(ValueError): apply.validate_entry(entry(translated='⟦0⟧⟦0⟧'))

    def test_reordering_keeps_values(self):
        r=dict(path='Example.swift',start=0,end=15,line=1,source='"\\(a) and \\(b)"',text='⟦0⟧ and ⟦1⟧',
               expressions=['\\(a)','\\(b)'],expressionRanges=[[1,5],[10,14]],opening='"',closing='"',
               translation='⟦1⟧和⟦0⟧',omittedEnglishGrammar={})
        self.assertIn('"\\(b)和\\(a)"',apply.rewrite(r['source'].encode(),[r]).decode())

    def test_unreviewed_source_is_rejected(self):
        with self.assertRaises(ValueError): apply.rewrite(b'"Hello \\(evil)"',[entry()])

    def test_source_injection_is_rejected(self):
        for text in ['a"; print(1); "b ⟦0⟧', '\\(execute()) ⟦0⟧']:
            with self.assertRaises(ValueError): apply.validate_entry(entry(translated=text))

    def test_catalog_is_scoped_and_does_not_change_protocol_files(self):
        paths={r['path'] for r in apply.load_catalog()}
        for name in ['MCPProtocol.swift','MCPSession.swift','MCPPage.swift','SafeStorage.swift','TidyDownloads.swift']:
            self.assertFalse(any(p.endswith('/'+name) for p in paths),name)
        for r in apply.load_catalog():
            self.assertNotIn('..',Path(r['path']).parts)
            self.assertFalse(Path(r['path']).is_absolute())

    def test_nested_interpolation_keeps_nested_translation(self):
        source='"Hello \\(title ?? "Default")"'
        data=source.encode(); a=data.index(b'\\('); b=data.rindex(b')')+1
        outer=dict(path='x',start=0,end=len(data),line=1,source=source,text='Hello ⟦0⟧',expressions=[data[a:b].decode()],expressionRanges=[[a,b]],opening='"',closing='"',translation='你好，⟦0⟧',omittedEnglishGrammar={})
        c=data.index(b'"Default"'); inner=dict(path='x',start=c,end=c+9,line=1,source='"Default"',text='Default',expressions=[],expressionRanges=[],opening='"',closing='"',translation='默认',omittedEnglishGrammar={})
        result=apply.rewrite(data,[outer,inner]).decode()
        self.assertIn('title ?? (CraL10n.isChinese ? "默认" : "Default")', result)
        self.assertTrue(result.endswith(': '+source+')'))


if __name__=='__main__': unittest.main()
