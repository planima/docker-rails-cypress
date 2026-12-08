ARG RUBY_VERSION
FROM cimg/ruby:${RUBY_VERSION}

# Install the same version of Node.js and Yarn as the 3.0.4-node image
ENV NODE_VERSION 24.11.1
RUN curl -L -o node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" && \
  sudo tar -xJf node.tar.xz -C /usr/local --strip-components=1 && \
  rm node.tar.xz && \
  sudo ln -s /usr/local/bin/node /usr/local/bin/nodejs

ENV YARN_VERSION 1.22.5
RUN curl -L -o yarn.tar.gz "https://yarnpkg.com/downloads/${YARN_VERSION}/yarn-v${YARN_VERSION}.tar.gz" && \
  sudo tar -xzf yarn.tar.gz -C /opt/ && \
  rm yarn.tar.gz && \
  sudo ln -s /opt/yarn-v${YARN_VERSION}/bin/yarn /usr/local/bin/yarn && \
  sudo ln -s /opt/yarn-v${YARN_VERSION}/bin/yarnpkg /usr/local/bin/yarnpkg

# cimg/ruby:4.0.x is Ubuntu 24.04, where the 64-bit time_t transition renamed
# libgtk2.0-0, libgtk-3-0 and libasound2 to their t64 packages and dropped libgconf-2-4.
RUN sudo apt-get update
RUN sudo apt-get install -y build-essential patch ruby-dev zlib1g-dev liblzma-dev libxml2-dev
RUN sudo apt-get install -y xvfb libgtk2.0-0t64 libnotify-dev libnss3 libxss1 libasound2t64
RUN sudo apt-get install -y libgtk-3-0t64 libgbm-dev libxtst6 xauth

# On Ubuntu 24.04 libheif's HEVC and AV1 decoders are separate plugin packages that libheif1
# only recommends, and cimg/ruby installs ImageMagick without recommends. Without them
# ImageMagick cannot read HEIC uploads. The Heroku stacks ship both plugins.
RUN sudo apt-get install -y libheif-plugin-libde265 libheif-plugin-aomdec
