from pathlib import Path
import stat
from tempfile import TemporaryDirectory
import unittest
from zipfile import BadZipFile, ZipFile, ZipInfo

from package import BUNDLE, MODULE, minimum_version, package_version, test_matrix, verify_package


class PackageTest(unittest.TestCase):
    def test_release_ref(self):
        self.assertEqual(package_version('refs/tags/v2.7.1'), '2.7.1')
        self.assertEqual(package_version('refs/tags/v2.7.1.1'), '2.7.1.1')
        self.assertEqual(package_version('refs/pull/42/merge'), '0.0.1')
        for ref in ('refs/tags/v2.7', 'refs/tags/v2.7.1oops', 'refs/tags/2.7.1'):
            with self.subTest(ref=ref), self.assertRaises(ValueError):
                package_version(ref)

    def test_minimum(self):
        self.assertEqual(minimum_version("    minimum_version => '26.05',\n"), '26.05')
        for source in ('', 'minimum_version => undef,',
                       "minimum_version => '26.05',\nminimum_version => '26.11',"):
            with self.subTest(source=source), self.assertRaises(ValueError):
                minimum_version(source)

    def test_matrix_keeps_minimum(self):
        refs = '\n'.join(f'x\trefs/heads/{b}' for b in
                         ('25.11.x', '26.05.x', '26.11.x', '27.05.x', 'main'))
        self.assertEqual(test_matrix(refs, '26.05')['include'], [
            {'branch': '26.05.x', 'image': '26.05'},
            {'branch': '26.11.x', 'image': '26.11'},
            {'branch': '27.05.x', 'image': '27.05'},
            {'branch': 'main', 'image': 'main'},
        ])
        self.assertEqual(len(test_matrix(refs, '26.11')['include']), 3)
        with self.assertRaises(ValueError):
            test_matrix(refs, '25.05')

    def test_archive(self):
        files = {MODULE: "minimum_version => '26.05',\n",
                 f'{BUNDLE}/openapi.json': '{}',
                 f'{BUNDLE}/staticapi.json': '{}'}
        expected = set(files)
        with TemporaryDirectory() as tmp:
            filename = Path(tmp) / 'test.kpz'

            def build(contents, extras=()):
                with ZipFile(filename, 'w') as archive:
                    for name, value in contents.items():
                        archive.writestr('./' + name, value)
                    for name, value in extras:
                        archive.writestr(name, value)

            build(files)
            verify_package(filename, expected, '26.05')
            bad_archives = [
                ({k: v for k, v in files.items() if k != MODULE}, ()),
                (files, [('Koha/unexpected', '')]),
                (files, [(MODULE, files[MODULE])]),
                (files, [('../escape', '')]),
                (files, [('Koha/../escape', '')]),
                (files, [('/Koha/absolute', '')]),
                ({**files, MODULE: "minimum_version => '25.11',\n"}, ()),
                ({**files, f'{BUNDLE}/openapi.json': 'invalid json'}, ()),
            ]
            symlink = ZipInfo('Koha/symlink')
            symlink.create_system = 3
            symlink.external_attr = (stat.S_IFLNK | 0o777) << 16
            bad_archives.append((files, [(symlink, '../outside')]))
            for i, (contents, extras) in enumerate(bad_archives):
                with self.subTest(case=i):
                    build(contents, extras)
                    with self.assertRaises(ValueError):
                        verify_package(filename, expected, '26.05')
            filename.write_bytes(b'not a zip')
            with self.assertRaises(BadZipFile):
                verify_package(filename, expected, '26.05')


if __name__ == '__main__':
    unittest.main()
