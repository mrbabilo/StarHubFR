import SwiftUI

/// One editable slot of the backpack or a chest: icon, name, id, quantity, quality, clear.
struct SaveSlotRow: View {
    @Binding var item: InventoryItem
    let icon: CGImage?
    let displayName: String
    @ObservedObject var localization: LocalizationStore

    var body: some View {
        HStack(spacing: 10) {
            ItemIconView(image: icon)
            VStack(alignment: .leading, spacing: 2) {
                Text(displayName)
                    .lineLimit(1)
                if !item.itemId.isEmpty {
                    Text(String(format: localization.L(L10n.Saves.labelValue), localization.L(L10n.Saves.itemId), item.itemId))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 12)
            if item.isObject {
                if item.qualityEditable { qualityPicker }
                Text(localization.L(L10n.Saves.itemQuantity))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                TextField("", value: $item.stack, formatter: SlotQuantityFormat.formatter)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 72)
            } else {
                Text(localization.L(L10n.Saves.nonObject))
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Button(role: .destructive) {
                item = InventoryItem.empty(slot: item.slotIndex)
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .iconHelp(localization.L(L10n.Saves.clearSlotHint))
        }
        .padding(.vertical, 2)
    }

    /// Star tinted by quality, then a menu of the game's four values; an unknown value read
    /// from the save stays selectable (and untouched) as « Other (n) ».
    private var qualityPicker: some View {
        HStack(spacing: 4) {
            Image(systemName: ItemQuality(rawValue: item.quality) == .normal ? "star" : "star.fill")
                .foregroundStyle(Self.tint(ItemQuality(rawValue: item.quality)))
                .accessibilityHidden(true)
            Picker(localization.L(L10n.Saves.itemQuality), selection: $item.quality) {
                ForEach(ItemQuality.allCases, id: \.self) { quality in
                    Text(name(quality)).tag(quality.rawValue)
                }
                if ItemQuality(rawValue: item.quality) == nil {
                    Text(String(format: localization.L(L10n.Saves.qualityOther), item.quality)).tag(item.quality)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .fixedSize()
            .help(localization.L(L10n.Saves.itemQuality))
        }
    }

    private func name(_ quality: ItemQuality) -> String {
        switch quality {
        case .normal: localization.L(L10n.Saves.qualityNormal)
        case .silver: localization.L(L10n.Saves.qualitySilver)
        case .gold: localization.L(L10n.Saves.qualityGold)
        case .iridium: localization.L(L10n.Saves.qualityIridium)
        }
    }

    private static func tint(_ quality: ItemQuality?) -> Color {
        switch quality {
        case .silver: Color(white: 0.7)
        case .gold: .yellow
        case .iridium: .purple
        case .normal, nil: .secondary
        }
    }
}
