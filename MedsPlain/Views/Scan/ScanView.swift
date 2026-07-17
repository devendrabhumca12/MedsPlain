import AVFoundation
import PhotosUI
import SwiftUI

struct ScanView: View {
    @Bindable var viewModel: ScanViewModel
    @Binding var navigationPath: [AppRoute]
    @Binding var activeSheet: AppSheet?

    @State private var showCamera = false
    @State private var photoSelection: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                availabilityBanner
                primaryActions
                privacyNote

                if let recent = viewModel.recentCard {
                    recentCardSection(recent)
                } else if !viewModel.isLoadingRecent {
                    emptyState
                }
            }
            .padding(20)
        }
        .navigationTitle("MedsPlain")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    activeSheet = .tutorial
                } label: {
                    Image(systemName: "questionmark.circle")
                }
                .accessibilityLabel("How it works")
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    activeSheet = .settings
                } label: {
                    Image(systemName: "gearshape")
                }
                .accessibilityLabel("Settings")
            }
        }
        .task {
            await viewModel.loadRecentCard()
            await viewModel.prewarmAI()
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker(
                onImagePicked: { image in
                    showCamera = false
                    handleImage(image)
                },
                onCancel: {
                    showCamera = false
                }
            )
            .ignoresSafeArea()
        }
        .alert("Camera Access Needed", isPresented: $viewModel.cameraPermissionDenied) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Enable camera access in Settings to scan medicine labels.")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Read any dosage label")
                .font(MPTypography.heroTitle)
                .accessibilityAddTraits(.isHeader)

            Text("Scan a medicine label and get a plain instruction card for dose, timing, and warnings.")
                .font(MPTypography.subtitle)
                .foregroundStyle(.secondary)
        }
    }

    private var availabilityBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .foregroundStyle(.secondary)
            Text(viewModel.modelAvailabilityMessage)
                .font(MPTypography.caption)
                .foregroundStyle(.secondary)
        }
        .mpCard()
        .accessibilityElement(children: .combine)
    }

    private var primaryActions: some View {
        VStack(spacing: 12) {
            Button {
                requestCameraAccess()
            } label: {
                Label("Scan Medicine Label", systemImage: "camera.fill")
            }
            .buttonStyle(MPButtonStyle())
            .accessibilityHint("Opens the camera to photograph a medicine dosage label")

            PhotoPicker(selection: $photoSelection) { data in
                navigationPath.append(.ocrReview(imageData: data))
                Haptics.light()
            }
        }
    }

    private var privacyNote: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.shield")
                .foregroundStyle(.secondary)
            Text("Analyzed on this iPhone. Never uploaded.")
                .font(MPTypography.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("No saved cards yet", systemImage: "tray")
                .font(MPTypography.sectionTitle)
            Text("Scan a medicine label to get plain dosage instructions.")
                .font(MPTypography.body)
                .foregroundStyle(.secondary)
        }
        .mpCard()
    }

    private func recentCardSection(_ card: SavedMedicationCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent")
                .font(MPTypography.sectionTitle)

            Button {
                navigationPath.append(.savedDetail(card))
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(card.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(card.analysis.plainSummary)
                        .font(MPTypography.body)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    Text(DateFormatting.relativeString(for: card.updatedAt))
                        .font(MPTypography.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .mpCard()
        }
    }

    private func requestCameraAccess() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showCamera = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                Task { @MainActor in
                    if granted {
                        showCamera = true
                    } else {
                        viewModel.cameraPermissionDenied = true
                    }
                }
            }
        default:
            viewModel.cameraPermissionDenied = true
        }
    }

    private func handleImage(_ image: UIImage) {
        guard let data = viewModel.prepareImageData(from: image) else { return }
        navigationPath.append(.ocrReview(imageData: data))
        Haptics.light()
    }
}
