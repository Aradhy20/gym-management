import React from "react";
import { Icon } from "@iconify/react";

const StatsCard = ({
  title,
  value,
  percentage,
  trend,
  trendText,
  icon,
  iconColor = "bg-info",
  className,
  ...props
}) => {
  return (
    <div
      className={`card h-100 stats-card-custom ${className || ""}`}
      {...props}
    >
      <div className="d-flex justify-content-between align-items-start gap-3">
        <div className="w-100 overflow-hidden">
          <div className="stats-card-title text-truncate">{title}</div>
          <div className="stats-card-value">{value}</div>

          {(percentage || trendText) && (
            <div className="d-flex align-items-center gap-2">
              {trend === "up" && (
                <span
                  className="bg-success-50 text-success-600 rounded-circle d-flex align-items-center justify-content-center flex-shrink-0"
                  style={{ width: 24, height: 24 }}
                >
                  <Icon icon="solar:arrow-right-up-outline" width={14} />
                </span>
              )}
              {trend === "down" && (
                <span
                  className="bg-danger-50 text-danger-600 rounded-circle d-flex align-items-center justify-content-center flex-shrink-0"
                  style={{ width: 24, height: 24 }}
                >
                  <Icon icon="solar:arrow-right-down-outline" width={14} />
                </span>
              )}
              {trend === "neutral" && (
                <span
                  className="bg-warning-50 text-warning-600 rounded-circle d-flex align-items-center justify-content-center flex-shrink-0"
                  style={{ width: 24, height: 24 }}
                >
                  <Icon icon="solar:minus-circle-outline" width={14} />
                </span>
              )}

              <span
                className={`fw-medium fs-sm flex-shrink-0 ${
                  trend === "up"
                    ? "text-success-600"
                    : trend === "down"
                      ? "text-danger-600"
                      : "text-secondary-light"
                }`}
              >
                {percentage}
              </span>
              <span className="stats-card-trend-text text-nowrap text-truncate w-100 d-block">
                {trendText}
              </span>
            </div>
          )}
        </div>

        <div
          className={`stats-card-icon ${iconColor} text-white flex-shrink-0`}
        >
          <Icon icon={icon} />
        </div>
      </div>
    </div>
  );
};

export default StatsCard;
