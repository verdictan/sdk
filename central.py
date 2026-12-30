"""Build source and public API archives for the four Maven Central clients."""
from html import escape
from pathlib import Path
from shutil import copyfile
from subprocess import check_output
from xml.etree import ElementTree
from zipfile import ZipFile, ZIP_DEFLATED

for directory, source, namespace in [
    ("java", "verdictan/Client.java", "verdictan"),
    ("groovy", "verdictan/groovy/Client.groovy", "verdictan.groovy"),
    ("kotlin", "src/main/kotlin/Client.kt", "verdictan.kotlin"),
    ("scala", "src/main/scala/Client.scala", "verdictan.scala"),
]:
    root = Path(directory)
    pom = root / "pom.xml"
    model = ElementTree.parse(pom)
    artifact = model.findtext("{*}artifactId")
    version = model.findtext("{*}version")
    target = Path(".build/central/io/github/verdictan") / artifact / version
    target.mkdir(parents=True, exist_ok=True)
    name = f"{artifact}-{version}"
    jar = root / "target" / (name + ".jar")
    copyfile(jar, target / jar.name)
    copyfile(pom, target / (name + ".pom"))
    with ZipFile(target / (name + "-sources.jar"), "w", ZIP_DEFLATED) as archive:
        archive.write(root / source, namespace.replace(".", "/") + "/" + Path(source).name)
        archive.write("LICENSE")
    classes = [namespace + ".Client"]
    if directory == "java":
        classes.append(namespace + ".Client$Response")
    elif directory != "groovy":
        classes.append(namespace + ".Response")
    api = check_output(["javap", "-classpath", str(jar), "-public", *classes], text=True)
    assert "gateways(" in api and "agents(" in api
    with ZipFile(target / (name + "-javadoc.jar"), "w", ZIP_DEFLATED) as archive:
        archive.write("LICENSE")
        archive.writestr("index.html", f"""<!doctype html><html lang="en"><meta charset="utf-8">
<title>{name} API</title><h1>{name}</h1>
<p>Use the control-plane URL and token to list resources.
Use the gateway URL and application token to send model requests.</p>
<a href="https://verdictan.com/docs/api/">Verdictan API documentation</a>
<a href="https://github.com/verdictan/sdk/tree/main/tests">Client examples</a>
<h2>Public JVM methods</h2><pre>{escape(api)}</pre></html>""")
