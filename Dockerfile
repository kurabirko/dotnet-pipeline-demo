# syntax=docker/dockerfile:1

# Restore and build run natively on the build machine and cross-target the final images.
# The publish output has no runtime identifier, so it runs on any target architecture.
FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:11.0 AS restore
WORKDIR /src

COPY global.json nuget.config Directory.Build.props Directory.Packages.props nswag.json nswag.targets ./
COPY Kurabirko.PipelineDemo.slnx ./

COPY src/Kurabirko.PipelineDemo.Client/Kurabirko.PipelineDemo.Client/Kurabirko.PipelineDemo.Client.csproj \
     src/Kurabirko.PipelineDemo.Client/Kurabirko.PipelineDemo.Client/packages.lock.json \
     src/Kurabirko.PipelineDemo.Client/Kurabirko.PipelineDemo.Client/
COPY src/Kurabirko.PipelineDemo.Service/Kurabirko.PipelineDemo.Service.csproj \
     src/Kurabirko.PipelineDemo.Service/packages.lock.json \
     src/Kurabirko.PipelineDemo.Service/
COPY src/Kurabirko.PipelineDemo.Tests/Kurabirko.PipelineDemo.Tests.csproj \
     src/Kurabirko.PipelineDemo.Tests/packages.lock.json \
     src/Kurabirko.PipelineDemo.Tests/

# NuGet HTTP cache mount: downloaded .nupkg responses are reused across builds,
# so a cold image layer can be repopulated without hitting the network again.
RUN --mount=type=cache,id=nuget-http,target=/root/.local/share/NuGet/http-cache \
    dotnet restore Kurabirko.PipelineDemo.slnx --locked-mode

FROM restore AS build
ARG TARGETARCH
# The client compiles the committed nswag/*.g.cs instead of regenerating it.
ENV SKIP_NSWAG_GENERATION=true
COPY config/ config/
COPY src/Kurabirko.PipelineDemo.Client/ src/Kurabirko.PipelineDemo.Client/
COPY src/Kurabirko.PipelineDemo.Service/ src/Kurabirko.PipelineDemo.Service/
COPY src/Kurabirko.PipelineDemo.Tests/ src/Kurabirko.PipelineDemo.Tests/

RUN --network=none \
    RID="linux-$([ "$TARGETARCH" = amd64 ] && echo x64 || echo "$TARGETARCH")" && \
    dotnet publish Kurabirko.PipelineDemo.slnx -c Release -r "$RID" --no-restore -p:ContinuousIntegrationBuild=true && \
    dotnet pack Kurabirko.PipelineDemo.slnx -c Release --no-restore -p:ContinuousIntegrationBuild=true

FROM scratch AS packages
COPY --from=build /src/artifacts/package/release/ /artifacts/package/release/

FROM mcr.microsoft.com/dotnet/aspnet:11.0.0-resolute-chiseled AS test
WORKDIR /tests
COPY --from=build /src/artifacts/publish/Kurabirko.PipelineDemo.Tests/release_*/ ./
ENTRYPOINT ["dotnet", "Kurabirko.PipelineDemo.Tests.dll"]

FROM mcr.microsoft.com/dotnet/aspnet:11.0.0-resolute-chiseled AS app
WORKDIR /app
COPY --from=build /src/artifacts/publish/Kurabirko.PipelineDemo.Service/release_*/ ./
ENTRYPOINT ["dotnet", "Kurabirko.PipelineDemo.Service.dll"]
