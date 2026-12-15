# Almond Examples

<table>
  <tr>
    <td>release</td>
    <td><a href="https://mybinder.org/v2/gh/almond-sh/examples/main?urlpath=lab%2Ftree%2Findex.ipynb"><img src="https://mybinder.org/badge_logo.svg" alt="Binder"></a> <a href="https://nbviewer.org/github/almond-sh/examples/tree/main/notebooks/index.ipynb"><img src="https://img.shields.io/badge/view%20on-nbviewer-brightgreen.svg" alt="nbviewer"></a> <a href="https://github.com/almond-sh/examples/actions/workflows/notebooks.yml?query=branch%3Amain"><img src="https://github.com/almond-sh/examples/actions/workflows/notebooks.yml/badge.svg?branch=main" alt="Notebooks"></a></td>
  </tr>
  <tr>
    <td>next</td>
    <td><a href="https://mybinder.org/v2/gh/almond-sh/examples/next?urlpath=lab%2Ftree%2Findex.ipynb"><img src="https://mybinder.org/badge_logo.svg" alt="Binder"></a> <a href="https://nbviewer.org/github/almond-sh/examples/tree/next/notebooks/index.ipynb"><img src="https://img.shields.io/badge/view%20on-nbviewer-brightgreen.svg" alt="nbviewer"></a> <a href="https://github.com/almond-sh/examples/actions/workflows/notebooks.yml?query=branch%3Anext"><img src="https://github.com/almond-sh/examples/actions/workflows/notebooks.yml/badge.svg?branch=next" alt="Notebooks"></a></td>
  </tr>
</table>

A collection of [Jupyter](https://jupyter.org/) notebooks showing what you can do with the [Almond](https://almond.sh) Scala kernel (see [`notebooks/index.ipynb`](notebooks/index.ipynb) for an overview).

The notebooks use almond 0.16.0 with Scala 2.13, except [the dedav4s one](notebooks/visualization/dedav4s.ipynb), that uses Scala 3.10.

## Run interactively on Binder
The easiest way to get started is to [run the examples on Binder](https://mybinder.org/v2/gh/almond-sh/examples/main?urlpath=lab%2Ftree%2Findex.ipynb).
All you need is a browser.

Binder is a service that allows you to create an executable environment out of a Git repository containing
Jupyter notebooks. That way, you can play with the examples and try new things without having to install anything locally.
Binder builds its environment from the [`Dockerfile`](Dockerfile) of this repository.

To try the examples with the latest snapshot of Almond, built from its `main` branch, [run them from the `next` branch](https://mybinder.org/v2/gh/almond-sh/examples/next?urlpath=lab%2Ftree%2Findex.ipynb) instead.
That branch follows `main`, but has its `Dockerfile` based on the [`almondsh/almond-snapshot`](https://hub.docker.com/r/almondsh/almond-snapshot) image. A [workflow](.github/workflows/next-branch.yml) updates it a few times a day, when `main` or that image change,
and [runs the notebooks on it](https://github.com/almond-sh/examples/actions/workflows/notebooks.yml?query=branch%3Anext) each time,
to check that they run fine with the almond snapshot.

## See Notebook Output in nbviewer
You can view the notebooks directly on GitHub, as it has a basic renderer for Jupyter notebooks. It doesn't execute any JavaScript though, which severely limits its ability to show dynamically generated plots, e.g. from plotly.

A much better option is to render them through [nbviewer](https://nbviewer.org/). nbviewer supports loading notebooks directly from a repo on GitHub.

**[List of all notebooks in this project in nbviewer](https://nbviewer.org/github/almond-sh/examples/tree/main/notebooks/index.ipynb)**

## Running locally
An even better way to learn about Jupyter and Almond is to run it locally so you can try things out for yourself.

### Via Docker
The [`Dockerfile`](Dockerfile) of this repository builds an image with the notebooks, based on the
["full" almond Docker image](https://almond.sh/docs/try-docker#full-images). CI publishes it as
[`almondsh/examples`](https://hub.docker.com/r/almondsh/examples) after the notebooks ran fine, so run it with

```bash
docker run -it --rm -p 8888:8888 almondsh/examples
```

Then copy the URL shown in the Docker output into your browser.

`almondsh/examples:next` is the image of the [`next` branch](#run-interactively-on-binder), with the latest almond snapshot.
To build the image from your clone of this repository instead, like after changing the notebooks or the
`Dockerfile`, run
```bash
docker build -t almond-examples .
docker run -it --rm -p 8888:8888 almond-examples
```

The image has the same JupyterLab setup as the [`dev.jupyter*` Mill commands](https://almond.sh/docs/dev-from-sources)
of almond: the [variable inspector](https://github.com/jupyterlab-contrib/jupyterlab-variableInspector)
(open it with "Open Variable Inspector", from the context menu of a notebook),
[almond-scalafmt](https://github.com/almond-sh/almond-scalafmt), plotly, [Jupyter AI](https://jupyter-ai.readthedocs.io/),
and the same default settings. Jupyter AI can chat with Claude and Codex, provided their credentials are passed to the
container, like
```bash
docker run -it --rm -p 8888:8888 -e ANTHROPIC_API_KEY -e OPENAI_API_KEY almondsh/examples
```

The image sets `JDK_JAVA_OPTIONS`, so that the kernels can run Spark (see [the Spark notebook](notebooks/spark.ipynb)).
To pass Java options of your own to the kernels, like `-Xmx8g`, use `JAVA_TOOL_OPTIONS` rather than
`JDK_JAVA_OPTIONS` (which would override the options of the image), like
```bash
docker run -it --rm -p 8888:8888 -e JAVA_TOOL_OPTIONS=-Xmx8g almondsh/examples
```

### Locally on your machine
To run these notebooks locally:
1. Clone this repository.
2. Install [JupyterLab](https://jupyterlab.readthedocs.io/en/stable/) (along with the [`plotly`](https://pypi.org/project/plotly/) Python package, for plotly charts to be shown in JupyterLab,
   and the `numpy`, `pandas` and `matplotlib` ones, for [the ScalaPy notebook](notebooks/scalapy.ipynb)).
3. Install an [Almond kernel](https://almond.sh/docs/quick-start-install) for Scala 2.13, with the id `scala213`, like
   ```bash
   cs launch --use-bootstrap almond:0.16.0 --scala 2.13.18 -- \
     --install --id scala213 --display-name "Scala 2.13" --variable-inspector --use-notebook-coursier-logger
   ```
   and, for [the dedav4s notebook](notebooks/visualization/dedav4s.ipynb), one for Scala 3.10, with the id `scala310`, like
   ```bash
   cs launch --use-bootstrap almond:0.16.0 --scala 3.10.1 -- \
     --install --id scala310 --display-name "Scala 3.10" --variable-inspector --use-notebook-coursier-logger
   ```
   (`--variable-inspector` makes the kernels track variables for the variable inspector, and
   `--use-notebook-coursier-logger` makes them show the progress of dependency downloads in the notebooks,
   like the Docker image does)
4. Run `jupyter lab` in the `notebooks` directory, open one of the example notebooks and play with it!

A couple of notebooks have extra local requirements that the Docker image already sets up:
- [the interactive computing article](notebooks/interactive_computing_article.ipynb) uses `reftree`, which needs [Graphviz](https://graphviz.org/) (`dot`) on the `PATH`,
- [the Spark notebook](notebooks/spark.ipynb) needs the `--add-opens` `JDK_JAVA_OPTIONS` from the [`Dockerfile`](Dockerfile) on Java 17 or later.

## Checking the notebooks
CI ([`.github/workflows/notebooks.yml`](.github/workflows/notebooks.yml)) runs all the notebooks in the Docker image, on each push to `main` and weekly, with the [Scala CLI](https://scala-cli.virtuslab.org)
script [`scripts/run-notebooks.sc`](scripts/run-notebooks.sc). It also runs them on the [`next` branch](#run-interactively-on-binder),
each time it's updated, to check them against the latest almond snapshot.
When all of them ran fine on `main` or `next`, it publishes the image as `almondsh/examples:latest` or `almondsh/examples:next`.
Cells showing code that doesn't compile or throws on purpose are tagged `raises-exception`: they must fail, and
no other cell may. To run some notebooks the same way locally, with the kernels installed as above:
```bash
scala-cli scripts/run-notebooks.sc -- notebooks/scala-tour notebooks/spark.ipynb
```
or with [Mill](https://mill-build.org), like
```bash
./mill 'notebook[scala-tour].check'  # notebooks/scala-tour
./mill 'notebook[spark].check'       # notebooks/spark.ipynb
./mill __.check                      # all of them
```
On PRs, CI only runs the notebooks affected by the PR, using
[Mill selective execution](https://mill-build.org/mill/large/selective-execution.html): each module of
[`build.mill`](build.mill) depends on the files its notebooks use, and on those all notebook runs use
(`build.mill`, the `Dockerfile`, `scripts/run-notebooks.sc` and `.github/workflows/notebooks.yml`).
