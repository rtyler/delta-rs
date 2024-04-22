/*
 * This Jenkinsfile is to help this project build outside of GitHub Actions
 * where Jenkins can support different types of hardware and operating systems
 */

pipeline {
  agent none

  triggers {
    // Build frequently to pick up new changes
    cron('H 0,8,16 * * *')
  }

  options {
    timeout(time: 2, unit: 'HOURS')
    buildDiscarder(logRotator(daysToKeepStr: '90'))
    disableConcurrentBuilds()
    timestamps()
  }

  stages {
    stage('Setup Properties') {
      steps {
        script {
          // Disable visibility except to Admins
          properties([authorizationMatrix(entries: [], inheritanceStrategy: nonInheriting())])
        }
      }
    }

    stage('Rust') {
      failFast true

      matrix {
        axes {
          axis {
            name 'PLATFORM'
            values 'fedora', 'freebsd'
          }
        }

        agent {
          label "${PLATFORM} && rust"
        }

        environment {
          CARGO_INCREMENTAL = '0'
          RUSTFLAGS = '-C debuginfo=line-tables-only'
        }

        stages {
          stage('Clean') {
            steps {
              echo 'Clean before every build'
              sh 'gmake clean'
            }
          }

          stage('Rebase on upstream') {
            steps {
              sh 'git remote remove upstream || true'
              sh 'git remote add -f upstream https://github.com/delta-io/delta-rs'
              sh 'git rebase upstream/main'
              echo 'Capturing the upstream SHA1 for reference'
              sh 'git rev-parse --short upstream/main > upstream-sha.txt'
              archiveArtifacts artifacts: 'upstream-sha.txt', fingerprint: true
            }
          }

          stage('Lint') {
            steps {
              sh 'gmake lint'
            }
          }
          stage('Test') {
            options {
              // This should help with flakey tests, like concurrency_local
              retry(1)
            }

            steps {
              sh 'gmake check test'
            }
          }
          stage('Docs') {
            steps {
              sh 'gmake doc'
            }
          }
        }
      }
    }

    stage('Python') {
      failFast true

      agent {
        label 'fedora && rust'
      }

      environment {
        CARGO_INCREMENTAL = '0'
        RUSTFLAGS = '-C debuginfo=line-tables-only'
      }

      stages {
        stage('Rebase on upstream') {
          steps {
            sh 'git remote remove upstream || true'
            sh 'git remote add -f upstream https://github.com/delta-io/delta-rs'
            sh 'git rebase upstream/main'
          }
        }

        stage('Prepare') {
          steps {
            dir('python') {
              echo 'Augmenting the python/Cargo.toml to get SHA1s on artifacts'
              sh '../ci/augment-version.sh'
              sh 'gmake setup-venv'
              sh '. venv/bin/activate && gmake setup develop && pip install maturin[zig]'
            }
          }
        }
        stage('Build') {
          steps {
            dir('python') {
              sh 'gmake setup-venv'
              sh '. venv/bin/activate && gmake check-rust check-python'
            }
          }
        }

        stage('Wheels') {
          failFast true

          matrix {
            axes {
              axis {
                name 'TARGET'
                values 'aarch64-unknown-linux-gnu', 'x86_64-unknown-linux-gnu'
              }
              axis {
                name 'COMPAT'
                values 'manylinux2010', 'manylinux2014'
              }
            }
            excludes {
              exclude {
                axis {
                  name 'TARGET'
                  values 'aarch64-unknown-linux-gnu'
                }
                axis {
                  name 'COMPAT'
                  values 'manylinux2010'
                }
              }
            }

            stages {
              stage('Build') {
                steps {
                  dir('python') {
                    sh ". \${HOME}/.cargo/env && . venv/bin/activate && maturin build --compatibility=${COMPAT} --release --target ${TARGET} --zig --strip"
                  }
                }
                post {
                  success {
                    archiveArtifacts artifacts: 'target/wheels/*.whl', fingerprint: true
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

// vim: ft=groovy ts=2 sw=2 et
